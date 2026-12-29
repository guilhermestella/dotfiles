require("smart-splits").setup {
    -- mux = { backend = "smart-splits-backend-tmux" },
    move = {
        at_edge = function(ctx)
            vim.system {
                "herdr-app",
                "do",
                "pane.go",
                "--direction",
                ctx.direction,
            }
        end,
    },
}
