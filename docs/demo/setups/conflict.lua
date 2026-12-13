-- Resolve conflicts with jj's builtin merge tool, so the demo needs no external program.
return {
	config = {
		cmd = {
			resolve_strategies = {
				{ name = "builtin", args = { "--tool", ":builtin" } },
			},
		},
	},
}
