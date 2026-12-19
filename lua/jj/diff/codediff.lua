local utils = require("jj.utils")
local file = require("jj.file")

---@type jj.diff
local diff = require("jj.diff")

--- `--repo <dir>` when jj runs in another directory than Neovim's, so CodeDiff opens that
--- repository. Older CodeDiff versions without `--repo` keep working in Neovim's directory.
--- @return string
local function repo_flag()
	local scope = diff.foreign_scope()
	return scope and (" --repo " .. vim.fn.fnameescape(scope)) or ""
end

---@type {dirs: string[], files: string[]}[]
local pending_launches = {}
---@type table<number, {dirs: string[], files: string[]}>
local artifacts_by_tab = {}
local temp_cleanup_registered = false

local function cleanup_artifacts(artifacts)
	if not artifacts then
		return
	end

	for _, file_path in ipairs(artifacts.files or {}) do
		local bufnr = vim.fn.bufnr(file_path)
		if bufnr ~= -1 and vim.api.nvim_buf_is_valid(bufnr) then
			pcall(vim.api.nvim_buf_delete, bufnr, { force = true })
		end
	end

	for _, dir_path in ipairs(artifacts.dirs or {}) do
		vim.fn.delete(dir_path, "rf")
	end
end

local function register_cleanup_hooks()
	if temp_cleanup_registered then
		return
	end
	temp_cleanup_registered = true

	local group = vim.api.nvim_create_augroup("JJCodediffTempCleanup", { clear = true })

	vim.api.nvim_create_autocmd("User", {
		group = group,
		pattern = "CodeDiffOpen",
		callback = function(args)
			local artifacts = table.remove(pending_launches, 1)
			if not artifacts then
				return
			end
			local tabpage = (args.data and args.data.tabpage) or vim.api.nvim_get_current_tabpage()
			artifacts_by_tab[tabpage] = artifacts
		end,
	})

	vim.api.nvim_create_autocmd("User", {
		group = group,
		pattern = "CodeDiffClose",
		callback = function(args)
			local tabpage = (args.data and args.data.tabpage) or vim.api.nvim_get_current_tabpage()
			local artifacts = artifacts_by_tab[tabpage]
			if artifacts then
				cleanup_artifacts(artifacts)
				artifacts_by_tab[tabpage] = nil
			end
		end,
	})

	vim.api.nvim_create_autocmd("VimLeavePre", {
		group = group,
		callback = function()
			for _, artifacts in pairs(artifacts_by_tab) do
				cleanup_artifacts(artifacts)
			end
			for _, artifacts in ipairs(pending_launches) do
				cleanup_artifacts(artifacts)
			end
			artifacts_by_tab = {}
			pending_launches = {}
		end,
	})
end

--- Write text lines to a temp file while preserving filename/extension for filetype detection.
--- @param original_path string
--- @param lines string[]
--- @param had_eol boolean
--- @return string|nil file_path
--- @return string|nil dir_path
local function write_temp_file_like(original_path, lines, had_eol)
	local dir = vim.fn.tempname()
	vim.fn.mkdir(dir, "p")

	local basename = vim.fs.basename(original_path or "")
	if not basename or basename == "" then
		basename = "jj-codediff.tmp"
	end

	local path = dir .. "/" .. basename
	local fh = io.open(path, "w")
	if not fh then
		vim.fn.delete(dir, "rf")
		return nil, nil
	end
	fh:write(table.concat(lines, "\n"))
	if had_eol then
		fh:write("\n")
	end
	fh:close()

	return path, dir
end

--- Givewn two changes, show their diff using codediff
--- @param left string
--- @param right string
local function diff_two_changes(left, right)
	local commit_id_left = utils.get_commit_id(left)
	if commit_id_left == nil then
		return
	end

	local commit_id_right = utils.get_commit_id(right)
	if commit_id_right == nil then
		return
	end

	--- Omit the commit id when left is the current revision,
	--- allowing codediff to use the actual file instead of a virtual buffer.
	local commit_id_current = utils.get_current_commit_id()
	if commit_id_current == commit_id_left then
		vim.cmd(string.format("CodeDiff%s %s", repo_flag(), commit_id_right))
		return
	end

	vim.cmd(string.format("CodeDiff%s %s %s", repo_flag(), commit_id_right, commit_id_left))
end

local function diff_two_changes_with_history(left, right)
	local commit_id_left = utils.get_commit_id(left)
	if commit_id_left == nil then
		return
	end

	local commit_id_right = utils.get_commit_id(right)
	if commit_id_right == nil then
		return
	end

	vim.cmd(string.format("CodeDiff%s history %s..%s", repo_flag(), commit_id_right, commit_id_left))
end

-----------------------------------------------------------------------
-- Codediff Backend
-----------------------------------------------------------------------

diff.register_backend("codediff", {
	diff_current = function(opts)
		if not utils.has_dependency("codediff") then
			return
		end

		local buf_name = vim.api.nvim_buf_get_name(0)
		local change_id, jj_path = utils.parse_jj_uri(buf_name)
		local revset = opts.rev or (change_id and (change_id .. "-")) or "@-"

		-- CodeDiff's public single-revision mode derives the path from the
		-- current buffer; it has no path argument. Run the command in the context
		-- of a short-lived window containing the requested working-copy file so a
		-- caller such as the jj status buffer does not need to become that file.
		if opts.path then
			local path, path_err = utils.normalize_relative_path(opts.path)
			if not path then
				utils.notify(path_err or "Could not resolve file path for CodeDiff", vim.log.levels.ERROR)
				return
			end

			local current_file = utils.resolve_cwd_path(path)
			local stat = vim.uv.fs_stat(current_file)
			if not stat or stat.type ~= "file" then
				utils.notify("File not found: " .. path, vim.log.levels.ERROR)
				return
			end

			local commit_id = utils.get_commit_id(revset)
			if not commit_id then
				return
			end

			local file_buf = vim.fn.bufadd(current_file)
			vim.fn.bufload(file_buf)

			-- Prefer an existing window for the file. Creating another window for a
			-- buffer that is already visible can fail with E36 in a crowded layout.
			local launcher_win = vim.fn.bufwinid(file_buf)
			local owns_launcher_win = false
			if launcher_win == -1 then
				local ok_win, win_or_err = pcall(vim.api.nvim_open_win, file_buf, false, {
					relative = "editor",
					row = 0,
					col = 0,
					width = 1,
					height = 1,
					style = "minimal",
					focusable = false,
				})
				if not ok_win then
					utils.notify(tostring(win_or_err or "Could not create CodeDiff launcher window"), vim.log.levels.ERROR)
					return
				end
				launcher_win = win_or_err
				owns_launcher_win = true
			end

			local ok_cmd, err = pcall(vim.api.nvim_win_call, launcher_win, function()
				vim.cmd(string.format("CodeDiff file %s", commit_id))
			end)
			if owns_launcher_win and vim.api.nvim_win_is_valid(launcher_win) then
				vim.api.nvim_win_close(launcher_win, true)
			end
			if not ok_cmd then
				utils.notify(err or "Could not launch CodeDiff", vim.log.levels.ERROR)
			end
			return
		end

		-- For jj:// buffers, compare the current in-memory buffer against <revset> for the same file.
		if change_id then
			local path = jj_path
			if not path or path == "" then
				utils.notify("Invalid jj:// buffer path", vim.log.levels.ERROR)
				return
			end

			-- Borrow the current buffer's encoding settings so the revision
			-- side is decoded in the same way as the current file.
			-- Assumes the encoding didn't change between revisions.
			local enc = file.get_buf_encoding(0)
			-- A file added since `revset` has no content there; show it as empty
			-- so it diffs as fully added rather than aborting the diff.
			local base_lines, base_had_eol, ok_read, _, absent = file.get_file_content(revset, path, enc)
			if not ok_read and not absent then
				utils.notify(string.format("Could not read `%s` from `%s` for CodeDiff", path, revset), vim.log.levels.ERROR)
				return
			end
			local cur_lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
			local cur_had_eol = vim.bo[0].eol

			local base_file, base_dir = write_temp_file_like(path, base_lines, base_had_eol)
			local cur_file, cur_dir = write_temp_file_like(path, cur_lines, cur_had_eol)
			if not base_file or not cur_file or not base_dir or not cur_dir then
				if base_dir then
					vim.fn.delete(base_dir, "rf")
				end
				if cur_dir then
					vim.fn.delete(cur_dir, "rf")
				end
				utils.notify("Failed to create temporary files for CodeDiff", vim.log.levels.ERROR)
				return
			end

			register_cleanup_hooks()
			local artifacts = {
				dirs = { base_dir, cur_dir },
				files = { base_file, cur_file },
			}
			table.insert(pending_launches, artifacts)

			local ok_cmd, err = pcall(function()
				vim.cmd(
					string.format("CodeDiff file %s %s", vim.fn.fnameescape(base_file), vim.fn.fnameescape(cur_file))
				)
			end)

			if not ok_cmd then
				-- remove the just-enqueued launch so the next CodeDiffOpen doesn't consume it
				if pending_launches[#pending_launches] == artifacts then
					table.remove(pending_launches)
				else
					for i = #pending_launches, 1, -1 do
						if pending_launches[i] == artifacts then
							table.remove(pending_launches, i)
							break
						end
					end
				end

				cleanup_artifacts(artifacts)
				utils.notify(err or "Could not launch CodeDiff", vim.log.levels.ERROR)
			end

			return
		end

		local commit_id = utils.get_commit_id(revset)
		if not commit_id then
			return
		end

		vim.cmd(string.format("CodeDiff file %s", commit_id))
	end,

	show_revision = function(opts)
		if not utils.has_dependency("codediff") then
			return
		end

		-- When comparing a revision we always compare it to it's parent to get the diff
		local right = string.format("%s-", opts.rev)

		diff_two_changes(opts.rev, right)
	end,

	diff_revisions = function(opts)
		if not utils.has_dependency("codediff") then
			return
		end

		-- `diff_two_changes` takes the target first.
		diff_two_changes(opts.right, opts.left)
	end,

	diff_history_revisions = function(opts)
		if not utils.has_dependency("codediff") then
			return
		end

		-- `diff_two_changes_with_history` takes the target first.
		diff_two_changes_with_history(opts.right, opts.left)
	end,
})
