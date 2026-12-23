-- Run with: nvim --headless -u tests/leader-layout.lua -i NONE
local root = vim.fs.dirname(vim.fs.dirname(debug.getinfo(1, "S").source:sub(2)))
vim.opt.rtp:prepend(root)
package.loaded["kitties.lazy"] = true
require("kitties")
vim.opt.rtp:prepend(vim.fn.stdpath("data") .. "/lazy/lazy.nvim")
vim.opt.loadplugins = true

local calls = 0
local spec = dofile(root .. "/lua/kitties/plugins/opencode.lua")
spec[1].config = function()
    package.loaded.opencode = {
        ask = function() calls = calls + 1 end,
        select = function() calls = calls + 1 end,
    }
end
for _, plugin in ipairs(dofile(root .. "/lua/kitties/plugins/editor.lua")) do
    if plugin[1] == "folke/which-key.nvim" then
        plugin.lazy = false
        plugin.event = nil
        spec[#spec + 1] = plugin
    end
end
require("lazy").setup(spec, {
    install = { missing = false },
    checker = { enabled = false },
    change_detection = { enabled = false },
    readme = { enabled = false },
})

local failures = {}
local function check_layout(expected)
    local status = vim.api.nvim_eval_statusline(vim.o.statusline, { maxwidth = 100 }).str
    if not status:find(" " .. expected .. " ", 1, true) or status:find("<ru>", 1, true) then
        failures[#failures + 1] = "Expected " .. expected .. " in statusline: " .. status
    end
end

local cases = {
    { name = "aa, paused", keys = { " ", "a", "a" } },
    { name = "as, paused", keys = { " ", "a", "s" } },
    { name = "aa, Visual, paused", keys = { "v", " ", "a", "a" } },
}
local function input(keys)
    vim.api.nvim_input(keys)
end
local function run(index)
    local case = cases[index]
    if not case then
        input("A<C-6>world<Esc>")
        vim.defer_fn(function()
            check_layout("EN")
            local line = vim.api.nvim_get_current_line()
            if line ~= "Hello мир world" or vim.bo.iminsert ~= 0 then
                failures[#failures + 1] = "Ctrl+6 input: " .. vim.inspect(line)
            end
            print(#failures == 0 and "PASS" or "FAIL: " .. table.concat(failures, ", "))
            vim.cmd(#failures == 0 and "qa!" or "cquit 1")
        end, 100)
        return
    end
    local before = calls
    for key_index, key in ipairs(case.keys) do
        vim.defer_fn(function() input(key) end, 300 * key_index)
    end
    vim.defer_fn(function()
        local count = calls - before
        print(case.name .. ": " .. count)
        if count ~= 1 then
            failures[#failures + 1] = case.name
        end
        input("<Esc>")
        vim.defer_fn(function() run(index + 1) end, 50)
    end, 300 * (#case.keys + 1))
end
vim.api.nvim_create_autocmd("VimEnter", {
    once = true,
    callback = function()
        check_layout("EN")
        -- Keep Russian input selected while testing Normal and Visual commands.
        input("iHello <C-6>vbh <Esc>")
        vim.defer_fn(function()
            check_layout("RU")
            if vim.bo.iminsert ~= 1 or vim.api.nvim_get_current_line() ~= "Hello мир " then
                failures[#failures + 1] = "Ctrl+6 did not enable Russian input"
            end
            run(1)
        end, 150)
    end,
})
