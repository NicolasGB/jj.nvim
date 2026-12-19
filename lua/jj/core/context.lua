--- @class jj.core.context
---
--- The directory jj commands run in, called the scope.
---
--- jj finds the repository from the directory it runs in, and prints file paths relative to it.
--- Without a scope, commands run in Neovim's working directory at the time they start, so a log
--- opened in one repository could run its actions in another one after a `:cd`, an `:lcd`
--- window or `autochdir`.
---
--- A scope is set at the entry points (a keymap of a plugin buffer, a `:J` command, an API
--- option such as `log({ cwd = ... })`) and followed by everything that runs from there:
--- - the runner and the terminal start jj in `M.cwd()`;
--- - buffers the plugin creates remember it (`M.stamp`), so their keymaps run in it again;
--- - callbacks that run later (a prompt, a job exit, `vim.schedule`) keep it with `M.bind`.
local M = {}

--- The scope of the code running now, set by `M.with` for as long as its function runs.
--- @type string|nil
local active = nil

--- Make a directory absolute and normalized, relative to `base` (default: `M.cwd()`).
--- Fails when it does not exist or is not a directory.
--- @param dir string
--- @param base? string
--- @return string|nil dir The absolute directory
--- @return string|nil err Why it cannot be used
function M.resolve(dir, base)
	if type(dir) ~= "string" or vim.trim(dir) == "" then
		return nil, "Directory is empty"
	end
	local path = vim.fs.normalize(dir)
	if not (vim.startswith(path, "/") or path:match("^%a:/")) then
		path = vim.fs.joinpath(base or M.cwd(), path)
	end
	-- `normalize` drops `.` and `..` segments. Symlinks are kept, like Neovim keeps them in
	-- buffer names, so paths built from the scope match the names of buffers already open.
	path = vim.fs.normalize(path)
	local stat = vim.uv.fs_stat(path)
	if not stat then
		return nil, "Directory does not exist: " .. path
	end
	if stat.type ~= "directory" then
		return nil, "Not a directory: " .. path
	end
	return path, nil
end

--- The scope of a buffer: the one it was created in.
--- @param buf? integer Buffer handle (default: current buffer)
--- @return string|nil
function M.of_buffer(buf)
	buf = buf or 0
	if not vim.api.nvim_buf_is_valid(buf) then
		return nil
	end
	local dir = vim.b[buf].jj_cwd
	return type(dir) == "string" and dir or nil
end

--- The scope set for the running code, else the one of the current buffer, else nil.
--- @return string|nil
function M.current()
	return active or M.of_buffer(0)
end

--- The directory to run jj in: the current scope, else Neovim's working directory.
--- @return string
function M.cwd()
	return M.current() or vim.fs.normalize(vim.uv.cwd() or ".")
end

--- Run `fn` in the scope `dir`, then restore the previous one, also when `fn` fails.
--- A nil `dir` runs `fn` in the current scope.
--- `fn` must not yield: the scope would stay set until it resumes.
--- @generic R
--- @param dir string|nil
--- @param fn fun(...): R
--- @return R
function M.with(dir, fn, ...)
	if not dir then
		return fn(...)
	end
	local previous = active
	active = dir
	local result = vim.F.pack_len(pcall(fn, ...))
	active = previous
	if not result[1] then
		-- Rethrown as it is, so callers and Neovim report the error of `fn` unchanged
		error(result[2], 0)
	end
	return select(2, vim.F.unpack_len(result))
end

--- Wrap `fn` so that it runs in the scope of now, whenever it is called.
--- For callbacks that run after the code that sets them returned: a prompt's answer, a job's
--- exit, `vim.schedule`. Without a scope, it keeps Neovim's working directory of now.
--- @generic F: function
--- @param fn F
--- @return F
function M.bind(fn)
	if fn == nil then
		return nil
	end
	local dir = M.cwd()
	return function(...)
		return M.with(dir, fn, ...)
	end
end

--- Make `buf` remember a scope, so its keymaps and the commands run from it use it.
--- @param buf integer
--- @param dir? string The scope (default: `M.cwd()`)
function M.stamp(buf, dir)
	if buf and vim.api.nvim_buf_is_valid(buf) then
		vim.b[buf].jj_cwd = dir or M.cwd()
	end
end

return M
