local M = {}

local multicursor_namespace = vim.api.nvim_create_namespace "nvim.multicursor"

-- Move the primary cursor onto an extra cursor's position, removing that extra cursor.
local function take_primary(lnum, col)
    vim.api.nvim_win_set_cursor(0, { lnum, col })
    for _, m in
        ipairs(
            vim.api.nvim_buf_get_extmarks(
                0,
                multicursor_namespace,
                { lnum - 1, col },
                { lnum - 1, col },
                {}
            )
        )
    do
        vim.api.nvim_buf_del_extmark(0, multicursor_namespace, m[1])
    end
end

local function next_word(add_cursor)
    local word = vim.fn.expand "<cword>"
    if word == "" then
        return
    end

    if add_cursor then
        local pos = vim.fn.searchpos([[\<]], "bcn", vim.fn.line ".")
        vim.api.nvim_buf_set_extmark(0, multicursor_namespace, pos[1] - 1, pos[2] - 1, {})
    end

    vim.fn.setreg("/", [[\V\C\<]] .. vim.fn.escape(word, [[\]]) .. [[\>]])
    vim.v.searchforward = 1
    vim.bo.follow = false
    vim.cmd "normal! n"
    local row, col = unpack(vim.api.nvim_win_get_cursor(0))
    take_primary(row, col)
    vim.bo.follow = true
end

-- add a cursor at the current word and jump to its next whole-word match.
function M.select_next_word()
    next_word(true)
end

-- skip the current word match and jump to the next whole-word match.
function M.skip_next_word()
    next_word(false)
end

return M
