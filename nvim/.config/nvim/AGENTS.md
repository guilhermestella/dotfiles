# Neovim configuration

A Neovim v0.12.x setup organized by feature.

## Layout

`init.lua` is three lines, in this order:

1. `require("vim._core.ui2").enable {}` — experimental message/cmdline layer,
   loaded before plugins.
2. `require "plugins"` — dependency declarations.
3. `require "core"` — all behavior.

### Plugins

Each file contains one plugin and its dependencies, with these exceptions:

- Plugins that share a goal, such as themes.
- Plugins used throughout the config whose setup must run early.

### Core

Core is separated into the following categories:

#### UI

All presentation concerns, such as the bufferline, statusline, and themes.

#### DEV

Development experience: completion, diagnostics, formatting, LSP, linting, etc.

#### Debug

Running tests and debugging software.

#### Tool

Anything that isn't UI, DEV, or Debug.

### Configuration

Each feature can contain the following files:

- `init.lua`: mandatory; requires only the files the feature uses, typically in
  the order `options`, `config`, `autocmds`, `keymaps`.
- `functions.lua`: helper functions for the feature, imported by its other
  files.
- `options.lua`: sets Neovim options.
- `config.lua`: configures the feature or its related plugins.
- `autocmds.lua`: autocommands for the feature.
- `keymaps.lua`: keymaps for the feature.

## Dynamic registration

As this configuration does not use default neovim sourced paths (e.g.: lsp/,
plugin/), some files are sourced manually. For example, plugins are loaded in
`plugins/init.lua`. The same happen to lsp and debug setup.

## Code quality

- Formatting rules are defined in `stylua.toml`.
- Prefer native Neovim APIs.
