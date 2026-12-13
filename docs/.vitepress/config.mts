import { defineConfig } from "vitepress";

export default defineConfig({
  title: "jj.nvim",
  description: "Jujutsu (jj) for Neovim, without leaving your editor.",
  lang: "en-US",
  cleanUrls: true,
  lastUpdated: true,
  sitemap: { hostname: "https://jj.nicolasgb.com" },
  head: [["link", { rel: "icon", type: "image/png", href: "/logo.png" }]],

  themeConfig: {
    logo: "/logo.png",
    search: { provider: "local" },

    nav: [
      { text: "Guide", link: "/guide/introduction" },
      { text: "Features", link: "/features/log" },
      { text: "Configuration", link: "/config/" },
      { text: "Reference", link: "/reference/commands" },
      { text: "Changelog", link: "https://github.com/NicolasGB/jj.nvim/releases" },
    ],

    // The sidebar is the reading order: newcomers go top to bottom.
    sidebar: [
      {
        text: "Guide",
        items: [
          { text: "Introduction", link: "/guide/introduction" },
          { text: "Installation", link: "/guide/installation" },
          { text: "Quick start", link: "/guide/quick-start" },
          { text: "Concepts", link: "/guide/concepts" },
        ],
      },
      {
        text: "Core features",
        items: [
          { text: "Log buffer", link: "/features/log" },
          { text: "Describe and commit", link: "/features/describe" },
          { text: "New, edit, abandon, undo", link: "/features/changes" },
          { text: "Status buffer", link: "/features/status" },
          { text: "Diff", link: "/features/diff" },
        ],
      },
      {
        text: "Rewriting history",
        items: [
          { text: "Squash", link: "/features/squash" },
          { text: "Rebase and duplicate", link: "/features/rebase" },
          { text: "Split", link: "/features/split" },
          { text: "Conflicts", link: "/features/conflicts" },
        ],
      },
      {
        text: "Sharing",
        items: [
          { text: "Bookmarks and tags", link: "/features/bookmarks" },
          { text: "Fetch, push and pull requests", link: "/features/remotes" },
        ],
      },
      {
        text: "Files and history",
        items: [
          { text: "Files at a revision", link: "/features/files" },
          { text: "Annotate", link: "/features/annotate" },
          { text: "Pickers", link: "/features/pickers" },
        ],
      },
      {
        text: "Configuration",
        items: [
          { text: "Overview and defaults", link: "/config/" },
          { text: "Keymaps", link: "/config/keymaps" },
        ],
      },
      {
        text: "Reference",
        items: [
          { text: "Commands", link: "/reference/commands" },
          { text: "Lua API", link: "/reference/lua-api" },
        ],
      },
    ],

    socialLinks: [{ icon: "github", link: "https://github.com/NicolasGB/jj.nvim" }],

    editLink: {
      pattern: "https://github.com/NicolasGB/jj.nvim/edit/main/docs/:path",
      text: "Edit this page on GitHub",
    },

    footer: {
      message: "Released under the MIT License.",
      copyright: "Copyright © Nicolas GB",
    },
  },
});
