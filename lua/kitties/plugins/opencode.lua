return {
    {
        "nickjvandyke/opencode.nvim",
        branch = "main", -- OpenCode v2 support
        keys = {
            {
                "<leader>aa",
                function()
                    require("opencode").ask("@this: ")
                end,
                mode = { "n", "x" },
                desc = "Ask OpenCode",
            },
            {
                "<leader>as",
                function()
                    require("opencode").select()
                end,
                mode = { "n", "x" },
                desc = "OpenCode actions",
            },
        },
    },
}
