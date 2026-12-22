return {
    capabilities = require("cmp_nvim_lsp").default_capabilities(),
    before_init = function(_, config)
        if vim.tbl_get(config, "settings", "python", "pythonPath") then
            return
        end
        local suffix = vim.fn.has("win32") == 1 and "Scripts/python.exe" or "bin/python"
        local root = config.root_dir or vim.fn.getcwd()
        local candidates = {}
        if vim.env.VIRTUAL_ENV and vim.env.VIRTUAL_ENV ~= "" then
            candidates[#candidates + 1] = vim.fs.joinpath(vim.env.VIRTUAL_ENV, suffix)
        end
        for _, env in ipairs({ ".venv", "venv" }) do
            candidates[#candidates + 1] = vim.fs.joinpath(root, env, suffix)
        end
        candidates[#candidates + 1] = vim.fn.exepath("python")
        candidates[#candidates + 1] = vim.fn.exepath("python3")
        for _, python in ipairs(candidates) do
            if python ~= "" and vim.fn.executable(python) == 1 then
                config.settings = vim.tbl_deep_extend("force", config.settings or {}, {
                    python = { pythonPath = python },
                })
                break
            end
        end
    end,
}
