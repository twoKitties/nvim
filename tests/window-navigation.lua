-- Run with: nvim --headless -u tests/window-navigation.lua -i NONE
local root = vim.fs.dirname(vim.fs.dirname(debug.getinfo(1, "S").source:sub(2)))
vim.opt.rtp:prepend(root)
package.loaded["kitties.lazy"] = true
require("kitties")

local function check(condition, message)
    if not condition then
        io.stderr:write(message .. "\n")
        vim.cmd("cquit 1")
    end
end

local bindings = {
    { "h", "leftabove vsplit" },
    { "j", "rightbelow split" },
    { "k", "leftabove split" },
    { "l", "rightbelow vsplit" },
}
local arrows = { "<A-Left>", "<A-Down>", "<A-Up>", "<A-Right>" }
local cases = {}
for _, mode in ipairs({ "n", "t" }) do
    for _, binding in ipairs(bindings) do
        local lhs = "<A-" .. binding[1] .. ">"
        check(vim.fn.maparg(lhs, mode) ~= "", "Missing mapping: " .. mode .. " " .. lhs)
        cases[#cases + 1] = { mode = mode, key = lhs, split = binding[2] }
    end
    for _, key in ipairs(arrows) do
        check(vim.fn.maparg(key, mode) == "", "Alt+arrow still intercepted: " .. mode .. " " .. key)
    end
end

local normal_buffer = vim.api.nvim_get_current_buf()
local terminal_buffer = vim.api.nvim_create_buf(false, true)
local terminal_input = {}
vim.api.nvim_open_term(terminal_buffer, {
    on_input = function(_, _, _, data)
        terminal_input[#terminal_input + 1] = data
    end,
})

local function passthrough(index)
    if not arrows[index] then
        print("PASS: 8 window-navigation cases and 4 Alt+arrow passthrough cases")
        vim.cmd("qa!")
        return
    end
    local window = vim.api.nvim_get_current_win()
    local before = #terminal_input
    vim.api.nvim_input(arrows[index])
    vim.defer_fn(function()
        check(vim.api.nvim_get_mode().mode == "t", "Alt+arrow left Terminal mode")
        check(vim.api.nvim_get_current_win() == window, "Alt+arrow changed window")
        check(#terminal_input > before, "Alt+arrow did not reach terminal")
        passthrough(index + 1)
    end, 60)
end

local function run(index)
    local case = cases[index]
    vim.cmd("only!")
    local source = vim.api.nvim_get_current_win()
    if not case then
        -- The preceding case left the terminal in Normal mode. Re-enter by buffer.
        vim.api.nvim_win_set_buf(source, normal_buffer)
        vim.api.nvim_win_set_buf(source, terminal_buffer)
        vim.defer_fn(function()
            check(vim.fn.mode() == "t", "Switching buffers did not resume terminal input")
            passthrough(1)
        end, 40)
        return
    end
    vim.api.nvim_win_set_buf(source, case.mode == "t" and terminal_buffer or normal_buffer)
    vim.cmd(case.split)
    local target = vim.api.nvim_get_current_win()
    vim.api.nvim_win_set_buf(target, normal_buffer)
    vim.api.nvim_set_current_win(source)
    vim.defer_fn(function()
        check(vim.api.nvim_get_mode().mode == case.mode, "Unexpected initial mode")
        vim.api.nvim_input(case.key)
        vim.defer_fn(function()
            check(vim.api.nvim_get_current_win() == target, "Navigation failed: " .. case.mode .. " " .. case.key)
            check(vim.api.nvim_get_mode().mode == "n", "Navigation did not enter Normal mode")
            if case.mode == "n" then
                run(index + 1)
                return
            end
            vim.api.nvim_set_current_win(source)
            vim.defer_fn(function()
                check(vim.fn.mode() == "t", "Returning to the terminal did not resume input")
                vim.api.nvim_input("<C-\\><C-n>")
                vim.defer_fn(function()
                    check(vim.fn.mode() == "n", "Manual Terminal-mode exit was overridden")
                    run(index + 1)
                end, 40)
            end, 40)
        end, 60)
    end, 40)
end

vim.api.nvim_create_autocmd("VimEnter", {
    once = true,
    callback = function()
        vim.defer_fn(function() run(1) end, 50)
    end,
})
