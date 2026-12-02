---
name: Neovim Sources
description: >-
  Map of authoritative places to research Neovim configuration — builtin help,
  runtime and Lua source, vim.pack, plugin docs, upstream Neovim, and official
  web docs. Use with the researcher agent to decide where to look and what to
  cite for init.lua, options, autocmds, keymaps, LSP, or plugin questions.
---

# Neovim Sources

Where Neovim configuration information lives. Prefer primary sources, confirm
signatures against bundled code, and cite the exact help tag, file path, or URL.
This skill only lists sources; follow the researcher agent's rules for
answering.

## 1. Builtin help

Canonical reference. Read the doc file behind the tag.

| Topic                                    | Help tag                          | Doc file                     |
| ---------------------------------------- | --------------------------------- | ---------------------------- |
| Lua API                                  | `:h api`                          | `runtime/doc/api.txt`        |
| Lua configuration guide                  | `:h lua-guide`                    | `runtime/doc/lua-guide.txt`  |
| Lua stdlib                               | `:h luaref`                       | `runtime/doc/luaref.txt`     |
| Writing plugins                          | `:h lua-plugin`                   | `runtime/doc/lua-plugin.txt` |
| Options                                  | `:h options`                      | `runtime/doc/options.txt`    |
| Autocmds and events                      | `:h autocmd`, `:h autocmd-events` | `runtime/doc/autocmd.txt`    |
| Keymaps                                  | `:h map`, `:h map-table`          | `runtime/doc/map.txt`        |
| Packages and `vim.pack`                  | `:h packages`, `:h vim.pack`      | `runtime/doc/pack.txt`       |
| LSP (`vim.lsp.config`, `vim.lsp.enable`) | `:h lsp`                          | `runtime/doc/lsp.txt`        |
| Diagnostics                              | `:h diagnostic`                   | `runtime/doc/diagnostic.txt` |
| Deprecated APIs                          | `:h deprecated`                   | `runtime/doc/deprecated.txt` |
| Release changes                          | `:h news`                         | `runtime/doc/news.txt`       |
| Neovim vs Vim differences                | `:h vim_diff`                     | `runtime/doc/vim_diff.txt`   |

Docs live under `$VIMRUNTIME/doc`. The path is install-specific; locate it with
`:echo $VIMRUNTIME` (the researcher cannot run shell, so ask the user to run it
when unknown).

## 2. Bundled Lua source

Exact behavior and signatures:

```
$VIMRUNTIME/lua/vim/pack.lua     # vim.pack
$VIMRUNTIME/lua/vim/lsp.lua      # LSP client
$VIMRUNTIME/lua/vim/keymap.lua   # vim.keymap
$VIMRUNTIME/lua/vim/_core/       # editor core bindings
```

Setup health: `:h :checkhealth` (the `:checkhealth` command).

## 3. Upstream Neovim

- Repository: https://github.com/neovim/neovim
- Docs: `runtime/doc/*.txt`
- Lua runtime: `runtime/lua/vim/`
- C internals: `src/nvim/`
- Issues and discussions: https://github.com/neovim/neovim/issues
- Release notes: https://github.com/neovim/neovim/releases
- Online manual: https://neovim.io/doc/ (mirrors `runtime/doc` under
  `/doc/user/`)

## 4. Plugin docs

For any plugin question, read the plugin first:

1. `doc/*.txt` help tags (e.g. `:h <plugin>`).
2. `README.md`.
3. Defaults in `lua/<plugin>/config.lua` or `init.lua`.
4. Upstream issues/discussions for behavior gaps.
5. Installed location: the `vim.pack` directory (`:h vim.pack-directory`).

## 5. Secondary sources

Use only after primary sources, and verify claims against docs or source:

- https://neovim.io — site, news, docs
- https://github.com/rockerBOO/awesome-neovim — plugin discovery
- Neovim Discourse, Matrix, r/neovim — context, not authority

The project uses `vim.pack`, so do not cite lazy.nvim, packer, or other manager
APIs unless the user names them.

## Choosing a source

1. API, option, event, or keymap behavior → section 1, then section 2 for exact
   signatures.
2. Plugin setup or troubleshooting → section 4, then upstream issues.
3. Version, deprecation, or compatibility → `news.txt`, `deprecated.txt`, then
   section 3 release notes.
4. Ambiguous or version-specific → verify against section 3; state plainly when
   something is unverified.
5. Community answers → only to find leads, never as the final citation.
