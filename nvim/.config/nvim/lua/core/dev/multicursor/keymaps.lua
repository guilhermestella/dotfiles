local fn = require "core.dev.multicursor.functions"
local set = vim.keymap.set

set("n", "<A-q>", fn.select_next_word)
set("n", "<A-Q>", fn.skip_next_word)
