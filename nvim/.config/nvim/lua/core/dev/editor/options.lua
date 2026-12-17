-- ════════════════════════════════════════════════════════════════════════════
-- Editor Behavior
-- ════════════════════════════════════════════════════════════════════════════
vim.o.mouse = "a" -- Enable mouse support
vim.o.clipboard = "unnamedplus" -- Use system clipboard for yank/paste
vim.o.undofile = true -- Persist undo history
vim.o.timeoutlen = 500 -- Time in ms to wait for a mapped key sequence to complete
vim.o.confirm = true -- Prompt for confirmation instead of failing unsaved changes
vim.o.autowriteall = true -- Automatically saves all files when quit

-- ════════════════════════════════════════════════════════════════════════════
-- Files
-- ════════════════════════════════════════════════════════════════════════════
vim.opt.fileencoding = "utf-8" -- File encoding for new files
vim.opt.writebackup = false -- Don't create backup while editing
vim.opt.swapfile = false -- Don't create swap files

-- ════════════════════════════════════════════════════════════════════════════
-- Fold (native treesitter folds; Neovim 0.11+)
-- ════════════════════════════════════════════════════════════════════════════
vim.o.foldmethod = "expr"
vim.o.foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.o.foldlevel = 99
vim.o.foldlevelstart = 99
