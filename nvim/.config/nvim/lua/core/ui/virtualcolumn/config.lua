local virtcolumn = require "virt-column"

virtcolumn.setup {
    virtcolumn = "100",
}

require("editorconfig").properties.max_line_length = function(bufnr, val)
    if val and val ~= "off" then
        vim.bo[bufnr].textwidth = tonumber(val) or 0
        virtcolumn.setup_buffer(bufnr, { virtcolumn = tostring(val) })
    else
        vim.bo[bufnr].textwidth = 0
        virtcolumn.setup_buffer(bufnr, { virtcolumn = "" })
    end
end
