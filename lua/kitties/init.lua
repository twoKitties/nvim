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

-- Russian ЙЦУКЕН keys act like their English counterparts outside Insert mode.
local function langmap_escape(keys)
    return vim.fn.escape(keys, [[;,."|\]])
end
vim.opt.langmap = table.concat({
    langmap_escape([[ёйцукенгшщзхъфывапролджэячсмитьбю]])
        .. ";" .. langmap_escape([[`qwertyuiop[]asdfghjkl;'zxcvbnm,.]]),
    langmap_escape([[ЁЙЦУКЕНГШЩЗХЪФЫВАПРОЛДЖЭЯЧСМИТЬБЮ]])
        .. ";" .. langmap_escape([[~QWERTYUIOP{}ASDFGHJKL:"ZXCVBNM<>]]),
}, ",")

-- diagnostics
vim.diagnostic.config({
    virtual_text = true,
    signs = true,
    underline = true,
})

-- keymaps
vim.keymap.set("n", "<leader>pv", vim.cmd.Ex, { desc = "Open netrw" })

-- Layout-independent window navigation, including from terminal applications.
for key, direction in pairs({
    Left = "h",
    Down = "j",
    Up = "k",
    Right = "l",
}) do
    local lhs = "<A-" .. key .. ">"
    local rhs = "<C-w>" .. direction
    local opts = { desc = "Focus window " .. key:lower(), silent = true }
    vim.keymap.set("n", lhs, rhs, opts)
    vim.keymap.set("t", lhs, "<C-\\><C-n>" .. rhs, opts)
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
