-- lua/kitties/init.lua
-- leader, must be before lazy
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- options
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.expandtab = true
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.softtabstop = 4
vim.opt.clipboard = "unnamedplus"
vim.opt.signcolumn = "yes"
vim.opt.termguicolors = true
vim.opt.scrolloff = 8
vim.opt.updatetime = 250
vim.opt.undofile = true

-- Ctrl+6 toggles Russian input in Insert mode with the OS layout set to English.
vim.opt.keymap = "russian-jcukenwin"
vim.opt.iminsert = 0
vim.opt.imsearch = -1

-- Replace the built-in <ru> flag, keeping the rest of Neovim's statusline.
local layout = [[%{% &buftype != '' && &buftype != 'terminal' ? '' : &iminsert == 1 ? '%#Special#RU%*' : 'EN' %}]]
local statusline = vim.o.statusline
if statusline == "" then
    statusline = "%<%f %h%w%m%r%=%(%k %)%-14.(%l,%c%V%) %P"
end
vim.o.statusline = statusline:gsub("%%k", function() return layout end, 1)

-- diagnostics
vim.diagnostic.config({
    virtual_text = true,
    signs = true,
    underline = true,
})

-- keymaps
vim.keymap.set("n", "<leader>pv", vim.cmd.Ex, { desc = "Open netrw" })

-- Leave Alt+arrows to terminal applications.
for key, direction in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
    local lhs = "<A-" .. key .. ">"
    local rhs = "<C-w>" .. key
    local opts = { desc = "Focus window " .. direction, silent = true }
    vim.keymap.set("n", lhs, rhs, opts)
    vim.keymap.set("t", lhs, "<C-\\><C-n>" .. rhs, opts)
end

local terminal_group = vim.api.nvim_create_augroup("KittiesTerminal", { clear = true })
-- Terminal mode bypasses 'keymap'. Mirror its printable keys only in the
-- terminal that selected Russian, keeping the same buffer-local indicator.
local russian_keys = vim.api.nvim_buf_get_keymap(0, "l")
local russian_key_desc = "Russian terminal character"
vim.api.nvim_create_autocmd("TermOpen", {
    group = terminal_group,
    callback = function(event)
        -- Insert-mode Ctrl+6 also changes the default for new buffers.
        vim.bo[event.buf].iminsert = 0
    end,
})
vim.keymap.set("t", { "<C-6>", "<C-^>" }, function()
    local enable = vim.bo.iminsert ~= 1
    for _, key in ipairs(russian_keys) do
        local mapping = vim.fn.maparg(key.lhs, "t", false, true)
        if enable and vim.tbl_isempty(mapping) then
            vim.keymap.set("t", key.lhs, key.rhs, { buf = 0, desc = russian_key_desc })
        elseif not enable and mapping.desc == russian_key_desc then
            vim.keymap.del("t", key.lhs, { buf = 0 })
        end
    end
    vim.bo.iminsert = enable and 1 or 0
    vim.cmd.redrawstatus()
end, { desc = "Toggle Russian terminal input" })

vim.api.nvim_create_autocmd("TermClose", {
    group = terminal_group,
    callback = function(event)
        if not vim.api.nvim_buf_is_valid(event.buf) then
            return
        end
        vim.b[event.buf].terminal_closed = true
        if vim.api.nvim_get_current_buf() == event.buf and vim.fn.mode() == "t" then
            vim.cmd.stopinsert()
        end
    end,
})
vim.api.nvim_create_autocmd({ "TermOpen", "BufEnter", "WinEnter" }, {
    group = terminal_group,
    callback = function(event)
        if vim.bo[event.buf].buftype ~= "terminal" then
            return
        end
        -- TermOpen can run for a background buffer, and splits can change buffers.
        vim.schedule(function()
            if vim.api.nvim_get_current_buf() == event.buf and not vim.b.terminal_closed then
                vim.cmd.startinsert()
            end
        end)
    end,
})

-- shader filetypes
vim.filetype.add({
    extension = {
        hlsl = "hlsl", hlsli = "hlsl",
        glsl = "glsl", vert = "glsl", frag = "glsl",
        comp = "glsl", geom = "glsl", tesc = "glsl", tese = "glsl",
        odin = "odin"
    },
})

-- plugins
-- Compatibility for plugins still using the deprecated Neovim 0.14 API.
if vim.nonnil then
    vim.F.if_nil = vim.nonnil
end
require("kitties.lazy")
