local virtcolumn = require "virt-column"
local editorconfig = require "editorconfig"

virtcolumn.setup {
    virtcolumn = "100",
}

editorconfig.properties.max_line_length = function(bufnr, val)
    if val and val ~= "off" then
        virtcolumn.setup {
            virtcolumn = val,
        }
    end
end
