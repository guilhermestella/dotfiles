local function to_file_name(path)
    return vim.fs.basename(path):gsub("%.lua$", "")
end

local function ignore_init(name)
    return name ~= "init"
end

function source_file(name)
    require("plugins." .. name)
end

vim.iter(vim.api.nvim_get_runtime_file("lua/plugins/*.lua", true))
    :map(to_file_name)
    :filter(ignore_init)
    :each(source_file)
