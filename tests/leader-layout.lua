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
local function termcodes(keys)
    return vim.api.nvim_replace_termcodes(keys, true, false, true)
end
local state = require("which-key.state")
local getchar = state.getchar
require("kitties.keyboard").setup_which_key()
assert(state.getchar == getchar, "which-key patch must be idempotent")
for _, case in ipairs({
    { "n", "ф", "a" },
    { "n", "Ф", "A" },
    { "v", "ы", "s" },
    { "i", "ф", "ф" },
    { "c", "ф", "ф" },
    { "n", "<Esc>", "<Esc>" },
    { "n", "<Left>", "<Left>" },
    { "n", "<BS>", "<BS>" },
}) do
    local previous = state.state
    state.state = { mode = { mode = case[1] } }
    vim.api.nvim_feedkeys(termcodes(case[2]), "t", false)
    local ok, key = state.getchar()
    state.state = previous
    assert(ok and key == termcodes(case[3]), "Unexpected key conversion: " .. case[1] .. " " .. case[2])
end
local cases = {
    { name = "Russian aa, paused", keys = { " ", "ф", "ф" } },
    { name = "English aa, paused", keys = { " ", "a", "a" } },
    { name = "Russian as, paused", keys = { " ", "ф", "ы" } },
    { name = "English as, paused", keys = { " ", "a", "s" } },
    { name = "Russian aa, Visual, paused", keys = { "v", " ", "ф", "ф" } },
    { name = "English aa, Visual, paused", keys = { "v", " ", "a", "a" } },
}
local function input(keys)
    vim.api.nvim_input(keys)
end
local function run(index)
    local case = cases[index]
    if not case then
        vim.api.nvim_buf_set_lines(0, 0, -1, false, { "" })
        input("iПривет мир<Esc>")
        vim.defer_fn(function()
            local line = vim.api.nvim_get_current_line()
            if line ~= "Привет мир" then
                failures[#failures + 1] = "Russian Insert text changed: " .. vim.inspect(line)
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
        vim.defer_fn(function() run(1) end, 150)
    end,
})
