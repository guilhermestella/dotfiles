local M = {}

local ns = vim.api.nvim_create_namespace "nvim.multicursor"

local function remove_cursor_mark(row, col)
    local marks = vim.api.nvim_buf_get_extmarks(
        0,
        ns,
        { row - 1, col },
        { row - 1, col },
        {}
    )
    for _, mark in ipairs(marks) do
        vim.api.nvim_buf_del_extmark(0, ns, mark[1])
    end
end

function M.select_next_word()
    local word = vim.fn.expand "<cword>"
    if word == "" then
        return
    end

    local pos = vim.fn.searchpos([[\<]], "bcn", vim.fn.line ".")
    vim.api.nvim_buf_set_extmark(0, ns, pos[1] - 1, pos[2] - 1, {})

    vim.fn.setreg("/", [[\V\C\<]] .. vim.fn.escape(word, [[\]]) .. [[\>]])
    vim.v.searchforward = 1
    vim.bo.follow = false
    vim.cmd "normal! n"
    vim.bo.follow = true

    local cursor = vim.api.nvim_win_get_cursor(0)
    remove_cursor_mark(cursor[1], cursor[2])
end

return M
