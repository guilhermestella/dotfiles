require("smart-splits").setup {
    mux = {
        backend = "smart-splits-backend-tmux",
        warn_if_unusable = false,
    },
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
