-- Use diffview.nvim as the diff backend.
return {
	deps = { "https://github.com/sindrets/diffview.nvim" },
	config = {
		diff = { backend = "diffview" },
	},
}
