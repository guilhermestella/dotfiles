require("smart-splits").setup {
    mux = {
        backend = {
            "smart-splits-backend-tmux",
            "smart-splits-backend-herdr-app",
        },
        warn_if_unusable = false,
    },
}
