--- @class jj.cmd.status
local M = {}

local utils = require("jj.utils")
local runner = require("jj.core.runner")
local parser = require("jj.core.parser")
local terminal = require("jj.ui.terminal")
local jj_args = require("jj.core.args")
local window = require("jj.core.window")

--- Handle restoring a file from the jj status buffer
--- Supports both renamed and non-renamed files
function M.handle_status_restore()
	local lines = utils.get_visual_selection(terminal.state.buf)
	if not lines then
		lines = { vim.api.nvim_get_current_line() }
	end

	--- @type jj.core.parser.status_file[]
	local files = {}

	for _, line in ipairs(lines) do
		local file_info = parser.parse_file_info_from_status_line(line)
		if file_info then
			table.insert(files, file_info)
		end
	end

	-- Return early if no files were found in the selection
	if #files == 0 then
		utils.notify("No files selected to restore", vim.log.levels.WARN)
		return
	end

	-- For each file found restore it
	local cmd = { "jj", "restore" }
	for _, file in ipairs(files) do
		if file.is_rename then
			-- If it's a rename add both old and new paths to the restore command
			vim.list_extend(cmd, { jj_args.fileset(file.old_path), jj_args.fileset(file.new_path) })
		else
			table.insert(cmd, jj_args.fileset(file.old_path))
		end
	end

	local action
	if #files == 1 then
		local file = files[1]
		if file.is_rename then
			action = ("restore changes to `%s` and `%s`"):format(file.old_path, file.new_path)
		else
			action = ("restore changes to `%s`"):format(file.old_path)
		end
	else
		action = ("restore changes to %d files"):format(#files)
	end

	utils.with_confirmation(require("jj.cmd").config.confirm_destructive_actions, action, function()
		local _, restore_success = runner.execute(cmd, "Failed to restore original file")
		if restore_success then
			local notif_msg = "Restored file:\n"
			if #files > 1 then
				notif_msg = "Restored files:\n"
			end

			for _, file in ipairs(files) do
				if file.is_rename then
					notif_msg = notif_msg .. "- `" .. file.old_path .. "` -> `" .. file.new_path .. "`\n"
				else
					notif_msg = notif_msg .. "- `" .. file.old_path .. "`\n"
				end
			end
			utils.notify(notif_msg, vim.log.levels.INFO)
			M.status() -- Refresh the status buffer after restoring files
		end
	end)
end

--- Handle opening a file from the jj status buffer
function M.handle_status_enter()
	local file_info = parser.parse_file_info_from_status_line(vim.api.nvim_get_current_line())

	if not file_info then
		return
	end

	local filepath = utils.resolve_cwd_path(file_info.new_path)
	if not filepath then
		return
	end
	local origin = window.get_origin()
	if require("jj").config.terminal.window.type == "floating" then
		terminal.close_floating_buffer()
	end

	local stat = vim.uv.fs_stat(filepath)
	if not stat then
		utils.notify("File not found: " .. filepath, vim.log.levels.ERROR)
		return
	end

	window.enter(filepath, origin)
	vim.cmd("edit " .. vim.fn.fnameescape(filepath))
end
--- Handle undoing form the status buffer
function M.handle_status_undo()
	require("jj.cmd").undo()
	M.status()
end

--- Handle undoing form the status buffer
function M.handle_status_redo()
	require("jj.cmd").redo()
	M.status()
end

--- Handle diffing the file under the cursor
function M.handle_diff_file()
	local diff = require("jj.diff")

	local file_info = parser.parse_file_info_from_status_line(vim.api.nvim_get_current_line())

	if not file_info then
		return
	end

	local filepath = utils.resolve_cwd_path(file_info.new_path)
	if not filepath then
		return
	end
	local origin = window.get_origin()
	if require("jj").config.terminal.window.type == "floating" then
		terminal.close_floating_buffer()
	end

	diff.diff_current({ path = filepath, origin_win = origin })
end

--- Resolve status keymaps from config
--- @return jj.core.buffer.keymap[]
function M.status_keymaps()
	local cmd = require("jj.cmd")
	local cfg = cmd.config.keymaps.status or {}

	--- @type jj.cmd.keymap_specs
	local specs = {
		open_file = {
			desc = "Open file under cursor",
			handler = M.handle_status_enter,
			modes = { "n" },
		},
		restore_file = {
			desc = "Restore file under cursor",
			handler = M.handle_status_restore,
			modes = { "n", "v" },
		},
		undo = {
			desc = "Undo last change",
			handler = M.handle_status_undo,
			modes = { "n" },
		},
		redo = {
			desc = "Redo last undone change",
			handler = M.handle_status_redo,
			modes = { "n" },
		},
		diff_file = {
			desc = "Diff file under cursor",
			handler = M.handle_diff_file,
			modes = { "n" },
		},
	}

	return cmd.resolve_keymaps_from_specs(cfg, specs)
end

local show_status

--- Jujutsu status
--- @param opts? {notify?: boolean, cwd?: string} `cwd`: directory to run jj in, relative to the current one
function M.status(opts)
	if not utils.ensure_jj() then
		return
	end

	local scope, scope_err = utils.resolve_scope(opts and opts.cwd)
	if not scope then
		utils.notify(scope_err or "Invalid directory", vim.log.levels.ERROR)
		return
	end
	require("jj.core.context").with(scope, show_status, opts)
end

--- @param opts? {notify?: boolean}
show_status = function(opts)

	local cmd = { "jj", "status", "--no-pager" }

	if opts and opts.notify then
		local output, success = runner.execute(cmd, "Failed to get status")
		if success then
			utils.notify(output and output or "", vim.log.levels.INFO)
		end
	else
		-- Default behavior: show in buffer
		terminal.run(cmd, M.status_keymaps())
	end
end

return M
