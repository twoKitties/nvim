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

-- Russian ЙЦУКЕН keys act like their English counterparts in Normal/Visual mode.
vim.opt.langmap = require("kitties.keyboard").langmap

-- diagnostics
vim.diagnostic.config({
    virtual_text = true,
    signs = true,
    underline = true,
})

-- keymaps
vim.keymap.set("n", "<leader>pv", vim.cmd.Ex, { desc = "Open netrw" })

-- English/Russian window navigation; leave Alt+arrows to terminal applications.
for _, binding in ipairs({
    { "h", "р", "left" },
    { "j", "о", "down" },
    { "k", "л", "up" },
    { "l", "д", "right" },
}) do
    local rhs = "<C-w>" .. binding[1]
    local opts = { desc = "Focus window " .. binding[3], silent = true }
    for _, key in ipairs({ binding[1], binding[2] }) do
        local lhs = "<A-" .. key .. ">"
        vim.keymap.set("n", lhs, rhs, opts)
        vim.keymap.set("t", lhs, "<C-\\><C-n>" .. rhs, opts)
    end
end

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
