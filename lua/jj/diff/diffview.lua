local utils = require("jj.utils")

---@type jj.diff
local diff = require("jj.diff")

-----------------------------------------------------------------------
-- Diffvew Backend
-----------------------------------------------------------------------

--- `-C<dir>` when jj runs in another directory than Neovim's, so Diffview opens that repository.
--- @return string
local function scope_flag()
	local scope = diff.foreign_scope()
	return scope and (" -C" .. vim.fn.fnameescape(scope)) or ""
end

--- Givewn two changes, show their diff using diffview.nvim
--- @param left string
--- @param right string
local function diff_two_changes(left, right)
	-- Extract the commit id from opts.rev
	local commit_id_left = utils.get_commit_id(left)
	if commit_id_left == nil then
		return
	end
	local commit_id_right = utils.get_commit_id(right)
	if commit_id_right == nil then
		return
	end

	vim.cmd(string.format("DiffviewOpen%s %s..%s", scope_flag(), commit_id_right, commit_id_left))
end

--- Get the flag that `DiffviewFileHistory` reads a range of revisions from.
--- The Git adapter reads `--range`. The Jujutsu adapter of diffview-plus.nvim
--- ignores `--range` and reads a revset from `--revisions`.
--- @return string
local function history_range_flag()
	-- Ask Diffview for the adapter of the current directory, as `DiffviewFileHistory` does.
	-- sindrets/diffview.nvim has no `get_adapter` and no Jujutsu adapter.
	local ok, adapter = pcall(function()
		local _, selected = require("diffview.vcs").get_adapter({
			cmd_ctx = { path_args = {}, cpath = diff.foreign_scope() },
		})
		return selected
	end)
	if ok and adapter and adapter.config_key == "jj" then
		return "--revisions"
	end

	return "--range"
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

	vim.cmd(
		string.format(
			"DiffviewFileHistory%s %s=%s..%s",
			scope_flag(),
			history_range_flag(),
			commit_id_right,
			commit_id_left
		)
	)
end

-- Register the diffview backend
diff.register_backend("diffview", {
	diff_current = function(opts)
		if not utils.has_dependency("diffview") then
			return
		end

		local buf_name = vim.api.nvim_buf_get_name(0)
		local change_id, jj_path = utils.parse_jj_uri(buf_name)
		local revset = opts.rev or (change_id and (change_id .. "-")) or "@-"

		local commit_id = utils.get_commit_id(revset)
		if not commit_id then
			return
		end

		local raw_path = opts.path or jj_path or "%"
		local path, err = utils.normalize_relative_path(raw_path)
		if not path then
			utils.notify(err or "Could not resolve file path for Diffview", vim.log.levels.ERROR)
			return
		end

		vim.cmd(string.format("DiffviewOpen%s %s -- %s", scope_flag(), commit_id, vim.fn.fnameescape(path)))
		vim.cmd("DiffviewToggleFiles")
	end,
	show_revision = function(opts)
		if not utils.has_dependency("diffview") then
			return
		end

		-- When comparing a revision we always compare it to it's parent to get the diff
		local right = string.format("%s-", opts.rev)

		diff_two_changes(opts.rev, right)
	end,
	diff_revisions = function(opts)
		if not utils.has_dependency("diffview") then
			return
		end

		-- `diff_two_changes` takes the target first.
		diff_two_changes(opts.right, opts.left)
	end,
	diff_history_revisions = function(opts)
		if not utils.has_dependency("diffview") then
			return
		end

		-- `diff_two_changes_with_history` takes the target first.
		diff_two_changes_with_history(opts.right, opts.left)
	end,
})
