local fn = require "core.dev.lsp.functions"
local mason = require "mason"
local mason_lspconfig = require "mason-lspconfig"
local mason_installer = require "mason-tool-installer"
local mason_dap = require "mason-nvim-dap"

local installer_opts = {
    ensure_installed = {
        -- LSP
        "angularls",
        "bashls",
        "cssls",
        "html",
        "jdtls",
        "json-lsp",
        "lemminx", -- xml
        "lua_ls",
        "marksman",
        "rust-analyzer",
        "vtsls",
        "vue_ls",
        "yaml-language-server",

        -- Formatter
        "google-java-format",
        "prettier",
        "stylua",
        "xmlformatter",
        "yamlfmt",

        -- Linters
        "eslint_d",
        "jsonlint",
        "luacheck",
        "markdownlint",
        "yamllint",

        -- DAP
        "java-debug-adapter",
        "java-test",
        "js-debug-adapter",
    },
}

local config_opts = {
    automatic_enable = {
        exclude = {
            "cssls",
            "html",
            "jdtls",
            "json-lsp",
            "lemminx",
            "lua_ls",
            "marksman",
            "rust-analyzer",
            "vtsls",
            "yaml-language-server",
        },
    },
}

mason.setup()
mason_lspconfig.setup(config_opts)
mason_installer.setup(installer_opts)
mason_dap.setup()
fn.source_lsps()
