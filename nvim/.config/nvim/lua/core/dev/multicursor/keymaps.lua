local fn = require "core.dev.multicursor.functions"
local set = vim.keymap.set

set("n", "<C-q>", fn.select_next_word)
