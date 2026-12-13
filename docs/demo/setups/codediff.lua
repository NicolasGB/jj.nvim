-- Use codediff.nvim as the diff backend. It downloads its native diff library
-- on first use (needs the network). Run it once before recording so the tape does not wait:
--   nvim --headless -u NONE --cmd "set rtp+=docs/demo/.deps/codediff.nvim" "+CodeDiff install" +qa
return {
	deps = { "https://github.com/esmuellert/codediff.nvim" },
	config = {
		diff = { backend = "codediff" },
	},
}
