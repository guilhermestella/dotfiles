local fn = require "core.debug.functions"

return function(runner, args)
    local arg = fn.split_args(args)
    table.insert(arg, "--watch=false")

    return {
        type = "pwa-node",
        request = "launch",
        name = "ng test",
        cwd = "${workspaceFolder}",
        program = "${workspaceFolder}" .. "/node_modules/.bin/" .. runner,
        args = arg,
        console = "integratedTerminal",
    }
end
