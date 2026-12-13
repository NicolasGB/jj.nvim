-- Binds <leader>bl to the line annotation, like an example keymap in the docs.
return {
	deps = {},
	config = {},
	after = function()
		vim.g.mapleader = " "
		vim.keymap.set("n", "<leader>bl", require("jj.annotate").line, { desc = "JJ blame" })
	end,
}
