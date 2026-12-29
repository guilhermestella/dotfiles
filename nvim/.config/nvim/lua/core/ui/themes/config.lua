require("catppuccin").setup {
    transparent_background = true,
    background = {
        light = "latte",
        dark = "mocha",
    },
}

require("dracula").setup {
    transparent_bg = true,
}

require("jellybeans").setup {
    transparent = true,
    background = {
        dark = "jellybeans_hc",
        light = "jellybeans_light",
    },
}

require("vscode").setup {
    transparent = true,
    group_overrides = {
        NeoTreeDimText = { fg = "NONE", bg = "NONE" },
        BufferTabpageFill = { fg = "NONE", bg = "NONE" },
        ColorColumn = { bg = "#303030" },
    },
}

vim.g.gruvbox_transparent_bd = 1
vim.g.gruvbox_material_transparent_background = 2

vim.cmd.colorscheme "vscode"
