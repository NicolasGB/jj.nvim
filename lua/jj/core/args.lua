local M = {}

--- Build a jj fileset string literal for a path.
--- jj path arguments use fileset syntax, so special characters like `$`
--- must be wrapped in jj string quotes.
---@param path string
---@return string
function M.fileset(path)
	return string.format('"%s"', path:gsub("\\", "\\\\"):gsub('"', '\\"'))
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
