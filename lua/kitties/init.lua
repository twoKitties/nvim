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
