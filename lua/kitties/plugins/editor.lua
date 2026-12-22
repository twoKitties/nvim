-- lua/kitties/plugins/editor.lua
local platform = require("kitties.platform")
return {
    {
        "nvim-telescope/telescope.nvim",
        branch = "0.1.x",
        dependencies = {
            "nvim-lua/plenary.nvim",
            {
                "nvim-telescope/telescope-fzf-native.nvim",
                build = platform.is_windows and function(plugin)
                    local configure = { "cmake", "-S", ".", "-B", "build", "-DCMAKE_BUILD_TYPE=Release" }
                    if vim.fn.executable("mingw32-make") == 1 then
                        vim.list_extend(configure, { "-G", "MinGW Makefiles" })
                    end
                    for _, cmd in ipairs({
                        configure,
                        { "cmake", "--build", "build", "--config", "Release", "--target", "install" },
                    }) do
                        local result = vim.system(cmd, { cwd = plugin.dir, text = true }):wait()
                        if result.code ~= 0 then
                            error("telescope-fzf-native build failed:\n" .. (result.stderr or "") .. (result.stdout or ""))
                        end
                    end
                end or "make",
            },
        },
        config = function()
            local telescope = require("telescope")
            telescope.setup({})

            -- load fzf AFTER telescope.setup, and guard against build failure
            local ok, _ = pcall(telescope.load_extension, "fzf")
            if not ok then
                vim.notify("telescope-fzf-native not built. Run :Lazy build telescope-fzf-native.nvim", vim.log.levels.WARN)
            end

            local builtin = require("telescope.builtin")
            vim.keymap.set("n", "<leader>pf", builtin.find_files, { desc = "Find files" })
            vim.keymap.set("n", "<C-p>", builtin.git_files, { desc = "Git files" })
            vim.keymap.set("n", "<leader>ps", function()
                builtin.grep_string({ search = vim.fn.input("Grep > ") })
            end, { desc = "Grep string" })
            vim.keymap.set("n", "<leader>pg", builtin.live_grep, { desc = "Live grep" })
        end,
    },
    {
        "nvim-neo-tree/neo-tree.nvim",
        branch = "v3.x",
        opts = {},
        config = function(_, opts)
            require("kitties.neotree").guard_cursor_restore()
            require("neo-tree").setup(opts)
        end,
        dependencies = {
            "nvim-lua/plenary.nvim",
            "MunifTanjim/nui.nvim",
            "nvim-tree/nvim-web-devicons",
        },
        keys = {
            { "<leader>e", "<cmd>Neotree toggle<cr>", desc = "File explorer" },
        },
    },
    {
        "folke/which-key.nvim",
        event = "VeryLazy",
        opts = {},
        config = function(_, opts)
            require("which-key").setup(opts)
            require("kitties.keyboard").setup_which_key()
        end,
        keys = {
            {
                "<leader>?",
                function()
                    require("which-key").show({ global = false })
                end,
                desc = "Buffer Local Keymaps (which-key)",
            },
        },
    },
}
