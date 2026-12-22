-- Requires Mason's pyright package.
-- Run with: nvim --headless -u tests/python-completion.lua -i NONE
local root = vim.fs.dirname(vim.fs.dirname(debug.getinfo(1, "S").source:sub(2)))
vim.opt.rtp:prepend(root)
package.loaded["kitties.lazy"] = true
require("kitties")
vim.opt.rtp:prepend(vim.fn.stdpath("data") .. "/lazy/lazy.nvim")
vim.opt.loadplugins = true

local function fail(message)
    io.stderr:write(message .. "\n")
    vim.cmd("cquit 1")
end
local success = false
local client
local spec = dofile(root .. "/lua/kitties/plugins/lsp.lua")
local completion = dofile(root .. "/lua/kitties/plugins/completion.lua")
local configure = completion.config
completion.config = function()
    configure()
    local cmp = require("cmp")
    cmp.event:on("menu_opened", function()
        vim.schedule(function()
            if success or vim.api.nvim_get_current_line() ~= "value." then
                return
            end
            for _, entry in ipairs(cmp.get_entries()) do
                if entry.source.name == "nvim_lsp" and entry:get_completion_item().label == "upper" then
                    success = true
                    if not client.config.settings.python.pythonPath then
                        fail("Python interpreter was not selected")
                        return
                    end
                    print("PASS: Pyright automatically completes str.upper after dot; Python: "
                        .. client.config.settings.python.pythonPath)
                    vim.cmd("qa!")
                    return
                end
            end
        end)
    end)
end
spec[#spec + 1] = completion
require("lazy").setup(spec, {
    install = { missing = false },
    checker = { enabled = false },
    change_detection = { enabled = false },
    readme = { enabled = false },
})

local pyright = vim.lsp.config.pyright
assert(pyright.cmd[1] == "pyright-langserver", "Pyright base config was not inherited")
assert(pyright.capabilities.textDocument.completion.completionItem.snippetSupport,
    "Pyright completion capabilities were not loaded")
local lua_ls = vim.lsp.config.lua_ls
assert(lua_ls.settings.Lua.runtime.version == "LuaJIT", "Lua overrides were not loaded")
assert(lua_ls.settings.Lua.workspace.checkThirdParty == false, "Lua workspace settings changed")
assert(vim.deep_equal(lua_ls.settings.Lua.diagnostics.globals, { "vim" }), "Lua globals changed")
assert(vim.deep_equal(vim.lsp.config.clangd.cmd,
    { "clangd", "--background-index", "--clang-tidy", "--header-insertion=never" }),
    "clangd command changed")
local explicit = { settings = { python = { pythonPath = "explicit-interpreter" } } }
pyright.before_init({}, explicit)
assert(explicit.settings.python.pythonPath == "explicit-interpreter", "Explicit Python was overridden")

vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(event)
        local attached = vim.lsp.get_client_by_id(event.data.client_id)
        if not attached or attached.name ~= "pyright" then
            return
        end
        client = attached
        assert(vim.tbl_contains(client.server_capabilities.completionProvider.triggerCharacters, "."))
        vim.defer_fn(function() vim.api.nvim_input("i") end, 100)
        for index, key in ipairs({ "v", "a", "l", "u", "e", "." }) do
            vim.defer_fn(function() vim.api.nvim_input(key) end, 200 + index * 80)
        end
    end,
})
vim.api.nvim_buf_set_name(0, root .. "/tests/completion_fixture.py")
vim.api.nvim_buf_set_lines(0, 0, -1, false, { 'value = "example"', "" })
vim.api.nvim_win_set_cursor(0, { 2, 0 })
vim.bo.filetype = "python"
vim.defer_fn(function()
    fail("Timed out waiting for automatic Python member completion")
end, 12000)
