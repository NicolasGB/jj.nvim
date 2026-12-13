-- Neovim config used for every demo recording.
-- Mirrors the author's own setup (everforest, lualine, ui2 cmdline, snacks
-- notifier, input and picker) so demos
-- look like a real editor. Loads jj.nvim from this repository with its
-- default configuration, and clones the other plugins into docs/demo/.deps
-- (git-ignored).

local demo_dir = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h")
local repo_root = vim.fn.fnamemodify(demo_dir, ":h:h")
local deps_dir = demo_dir .. "/.deps"

local function dep(url)
	local path = deps_dir .. "/" .. url:match("[^/]+$")
	if not vim.uv.fs_stat(path) then
		vim.fn.system({ "git", "clone", "--quiet", "--depth=1", url, path })
	end
	vim.opt.runtimepath:prepend(path)
end

dep("https://github.com/neanias/everforest-nvim")
dep("https://github.com/nvim-lualine/lualine.nvim")
dep("https://github.com/nvim-tree/nvim-web-devicons")
dep("https://github.com/rachartier/tiny-cmdline.nvim")
-- Shows the keys pressed in a small floating window, so viewers can follow along.
dep("https://github.com/NStefan002/screenkey.nvim")
-- Notifications (top-right), so vim.notify output is visible in recordings.
dep("https://github.com/folke/snacks.nvim")
vim.opt.runtimepath:prepend(repo_root)

-- Optional per-demo setup: JJ_DEMO_SETUP=<name> loads setups/<name>.lua, which
-- returns { deps = { urls... }, config = { jj.nvim options }, after = function() end }.
local demo_setup = {}
if vim.env.JJ_DEMO_SETUP and vim.env.JJ_DEMO_SETUP ~= "" then
	demo_setup = dofile(demo_dir .. "/setups/" .. vim.env.JJ_DEMO_SETUP .. ".lua")
end
for _, url in ipairs(demo_setup.deps or {}) do
	dep(url)
end

-- Options
local opt = vim.opt
opt.number = true
opt.relativenumber = true
opt.cursorline = true
opt.tabstop = 4
opt.shiftwidth = 4
opt.expandtab = true
opt.wrap = false
opt.swapfile = false
opt.shada = ""
opt.hlsearch = false
opt.equalalways = false
opt.splitright = true
opt.splitbelow = true
opt.termguicolors = true
opt.scrolloff = 10
opt.signcolumn = "yes"
opt.updatetime = 50
opt.showmode = false

-- Colorscheme
require("everforest").setup({
	background = "hard",
	transparent_background_level = 2,
	float_style = "dim",
	on_highlights = function(hl, _)
		hl.LspInlayHint = { fg = "#6C7E8C", bold = true }
		hl["@comment"] = { fg = "#F5A044", italic = true }
		hl["@comment.documentation"] = { link = "Comment" }
		hl["@comment.jjdescription"] = { link = "Comment" }
	end,
})
vim.cmd.colorscheme("everforest")
vim.api.nvim_set_hl(0, "NormalFloat", { bg = "NONE" })
vim.api.nvim_set_hl(0, "FloatBorder", { bg = "NONE" })
vim.api.nvim_set_hl(0, "FloatTitle", { bg = "NONE" })

-- Command line: Neovim's ui2 with a floating cmdline
require("vim._core.ui2").enable({})
vim.o.cmdheight = 0
require("tiny-cmdline").setup({ native_types = {} })

-- Statusline
require("lualine").setup({
	options = {
		theme = "auto",
		component_separators = { left = "", right = "" },
		section_separators = { left = "", right = "" },
	},
	sections = {
		lualine_a = { "mode" },
		lualine_b = { "diff", "diagnostics" },
		lualine_c = { "filename" },
		lualine_x = { "encoding", "fileformat", "filetype" },
		lualine_y = { "progress" },
		lualine_z = { "location" },
	},
	inactive_sections = {
		lualine_c = { "filename" },
		lualine_x = { "location" },
	},
})

-- Notifier, input and picker: vim.notify, vim.ui.input and vim.ui.select all go
-- through snacks, like in the author's setup. Must run before jj.nvim loads.
require("snacks").setup({
	notifier = { enabled = true, timeout = 3000 },
	input = { enabled = true },
	picker = { enabled = true },
	styles = { notification = { wo = { wrap = true } } },
})

-- The plugin being demoed, with its default configuration so the keys shown
-- in the videos match the documentation.
require("jj").setup(demo_setup.config or {})
if demo_setup.after then
	demo_setup.after()
end

-- Key overlay (bottom-right, so it does not overlap snacks notifications)
local ok, screenkey = pcall(require, "screenkey")
if ok then
	screenkey.setup({
		win_opts = {
			relative = "editor",
			anchor = "SE",
			row = vim.o.lines - 2,
			col = vim.o.columns - 1,
			width = 30,
			height = 1,
			border = "rounded",
			title = " keys ",
			title_pos = "center",
		},
		clear_after = 4,
		compress_after = 5,
		group_mappings = true,
	})
	vim.schedule(function()
		vim.cmd("Screenkey toggle")
	end)
end
