-- ════════════════════════════════════════════════════════════════════════════
-- UI
-- ════════════════════════════════════════════════════════════════════════════
local set = vim.o
local seto = vim.opt

set.updatetime = 500
set.number = true
set.relativenumber = true
set.wrap = false
set.breakindent = true -- Wrapped lines preserve indentation
set.linebreak = true -- Wrap lines at word boundaries
seto.shortmess:append "I"
seto.fillchars:append { eob = " " }
seto.signcolumn = "yes:2"
