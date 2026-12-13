-- Binds the jj.nvim pickers to a few keys so the demo does not type Lua.
-- init.lua already enables the snacks.nvim picker.
return {
	deps = {},
	config = {
		picker = { snacks = {} },
	},
	after = function()
		vim.g.mapleader = " "
		local picker = require("jj.picker")
		vim.keymap.set("n", "<leader>gj", picker.status, { desc = "JJ picker status" })
		vim.keymap.set("n", "<leader>gh", picker.file_history, { desc = "JJ picker file history" })
	end,
}
