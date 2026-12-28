local M = {}

--- Build a jj fileset string literal for a path.
--- jj path arguments use fileset syntax, so special characters like `$`
--- must be wrapped in jj string quotes.
---@param path string
---@return string
function M.fileset(path)
	return string.format('"%s"', path:gsub("\\", "\\\\"):gsub('"', '\\"'))
end

--- Take `-R <dir>` / `--repository <dir>` (or `-R<dir>`, `--repository=<dir>`) out of `:J`
--- arguments: jj's global flag to run in another repository. Like jj, accepts it anywhere before
--- a `--`. Left to jj, the command would run there but not what follows it, such as the keymaps
--- of the log.
---@param args string[]
---@return string[] args The arguments without the flag
---@return string|nil dir The directory it named
function M.take_repository(args)
	for i, arg in ipairs(args) do
		if arg == "--" then
			break
		end
		local dir, count
		if arg == "-R" or arg == "--repository" then
			dir, count = args[i + 1], 2
		else
			dir, count = arg:match("^%-R(.+)$") or arg:match("^%-%-repository=(.+)$"), 1
		end
		if dir then
			return vim.list_extend(vim.list_slice(args, 1, i - 1), args, i + count), dir
		end
	end
	return args, nil
end

--- Split a command line into arguments.
--- Arguments are separated by whitespace. Single or double quotes keep text
--- together as one argument and are removed. A backslash escapes the next
--- character when it is a quote, whitespace or a backslash.
---@param str string
---@return string[]
function M.split(str)
	local args = {}
	local cur = {}
	local has_token = false
	local quote = nil
	local i = 1
	while i <= #str do
		local c = str:sub(i, i)
		local nxt = str:sub(i + 1, i + 1)
		if c == "\\" and nxt ~= "" and nxt:match("[\"'\\%s]") then
			table.insert(cur, nxt)
			has_token = true
			i = i + 1
		elseif quote then
			if c == quote then
				quote = nil
			else
				table.insert(cur, c)
			end
		elseif c == '"' or c == "'" then
			quote = c
			has_token = true
		elseif c:match("%s") then
			if has_token then
				table.insert(args, table.concat(cur))
				cur = {}
				has_token = false
			end
		else
			table.insert(cur, c)
			has_token = true
		end
		i = i + 1
	end
	if has_token then
		table.insert(args, table.concat(cur))
	end
	return args
end

return M
