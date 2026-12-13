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
      { text: "Changelog", link: "https://github.com/NicolasGB/jj.nvim/releases" },
    ],

    // The sidebar is the reading order: newcomers go top to bottom.
    sidebar: [
      {
        text: "Guide",
        items: [
          { text: "Introduction", link: "/guide/introduction" },
          { text: "Installation", link: "/guide/installation" },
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
