-- Run with: nvim --headless -u tests/terminal-layout.lua -i NONE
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

local function terminal()
    local term = { buf = vim.api.nvim_create_buf(false, true), input = "" }
    vim.api.nvim_open_term(term.buf, {
        on_input = function(_, _, _, data)
            term.input = term.input .. data
        end,
    })
    vim.api.nvim_win_set_buf(0, term.buf)
    term.win = vim.api.nvim_get_current_win()
    return term
end

local function expect(term, language, text)
    local status = vim.api.nvim_eval_statusline(vim.o.statusline, { winid = term.win, maxwidth = 100 }).str
    check(status:find(" " .. language .. " ", 1, true), "Expected " .. language .. " in " .. status)
    check(term.input == text, "Expected " .. text .. ", received " .. vim.inspect(term.input))
end

local function run()
    -- Simulate opening terminals after selecting Russian in an editor.
    vim.opt.iminsert = 1
    local editor = vim.api.nvim_get_current_buf()
    local left = terminal()
    vim.cmd("rightbelow vsplit")
    local right = terminal()
    local steps = {
        { right, "EN", "", "<C-6>Vbh/<A-h>" },
        { left, "EN", "", "git<A-l>" },
        { right, "RU", "Мир.", " vbh" },
        { right, "RU", "Мир. мир", "<C-^>test<A-h>" },
        { left, "EN", "git", "<C-6>z<A-l>" },
        { right, "EN", "Мир. мирtest", "ls" },
        { right, "EN", "Мир. мирtestls" },
    }
    local function step(index)
        local term, language, text, keys = unpack(steps[index])
        check(vim.api.nvim_get_current_win() == term.win, "Wrong window at step " .. index)
        check(vim.fn.mode() == "t", "Unexpected mode " .. vim.fn.mode() .. " at step " .. index)
        expect(term, language, text)
        if index == 2 then
            expect(right, "RU", "Мир.")
        end
        if keys then
            vim.api.nvim_input(keys)
            vim.defer_fn(function() step(index + 1) end, 80)
        else
            expect(left, "RU", "gitя")
            check(vim.bo[editor].iminsert == 1 and vim.go.iminsert == 1, "Editor layout changed")
            print("PASS: independent terminal input and statuslines")
            vim.cmd("qa!")
        end
    end
    vim.defer_fn(function() step(1) end, 80)
end

vim.api.nvim_create_autocmd("VimEnter", { once = true, callback = vim.schedule_wrap(run) })
