-- Run with: nvim --headless -u tests/completion.lua -i NONE
local root = vim.fs.dirname(vim.fs.dirname(debug.getinfo(1, "S").source:sub(2)))
vim.opt.rtp:prepend(root)
package.loaded["kitties.lazy"] = true
require("kitties")
vim.opt.rtp:prepend(vim.fn.stdpath("data") .. "/lazy/lazy.nvim")
vim.opt.loadplugins = true
require("lazy").setup({ dofile(root .. "/lua/kitties/plugins/completion.lua") }, {
    install = { missing = false },
    checker = { enabled = false },
    change_detection = { enabled = false },
    readme = { enabled = false },
})
vim.bo.filetype = "python"
vim.api.nvim_buf_set_lines(0, 0, -1, false, {
    "example_member = 1",
    "another_word = 2",
    "obj.",
})
vim.api.nvim_win_set_cursor(0, { 3, 3 })

local function check(condition, message)
    if not condition then
        io.stderr:write(message .. "\n")
        vim.cmd("cquit 1")
    end
end
local cmp
local stages = {
    function() vim.api.nvim_input("A") end,
    function()
        cmp = require("cmp")
        check(not cmp.visible(), "Menu should initially be closed")
        vim.api.nvim_input("<C-n>")
    end,
    function()
        check(vim.fn.pumvisible() == 0, "Ctrl+n fell back to native completion")
        check(#cmp.get_entries() > 0 and cmp.visible(), "Ctrl+n did not open cmp")
        check(vim.api.nvim_get_current_line() == "obj.", "Opening cmp changed the text")
        vim.api.nvim_input("<C-n>")
    end,
    function()
        check(cmp.get_selected_entry() ~= nil, "Ctrl+n did not select an item")
        check(vim.api.nvim_get_current_line() == "obj.", "Selecting an item changed the text")
        vim.api.nvim_input("<C-p>")
    end,
    function()
        check(vim.fn.pumvisible() == 0 and cmp.visible(), "Ctrl+p left cmp")
        check(vim.api.nvim_get_current_line() == "obj.", "Previous selection changed the text")
        cmp.abort()
    end,
    function()
        check(not cmp.visible(), "Menu did not close")
        vim.api.nvim_input("<C-p>")
    end,
    function()
        check(vim.fn.pumvisible() == 0, "Ctrl+p fell back to native completion")
        check(#cmp.get_entries() > 0 and cmp.visible(), "Ctrl+p did not open cmp")
        check(vim.api.nvim_get_current_line() == "obj.", "Opening cmp changed the text")
        print("PASS: Ctrl+n/Ctrl+p open and navigate cmp without native fallback or text insertion")
        vim.cmd("qa!")
    end,
}
local function run(index)
    stages[index]()
    if stages[index + 1] then
        vim.defer_fn(function() run(index + 1) end, 200)
    end
end
vim.api.nvim_create_autocmd("VimEnter", {
    once = true,
    callback = function() vim.defer_fn(function() run(1) end, 100) end,
})
