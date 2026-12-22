-- Run with: nvim --headless -u tests/neotree.lua -i NONE
local root = vim.fs.dirname(vim.fs.dirname(debug.getinfo(1, "S").source:sub(2)))
vim.opt.rtp:prepend(root)
package.loaded["kitties.lazy"] = true
require("kitties")
vim.opt.rtp:prepend(vim.fn.stdpath("data") .. "/lazy/lazy.nvim")
vim.opt.loadplugins = true
local spec
for _, plugin in ipairs(dofile(root .. "/lua/kitties/plugins/editor.lua")) do
    if plugin[1] == "nvim-neo-tree/neo-tree.nvim" then
        spec = plugin
    end
end
require("lazy").setup({ spec }, {
    install = { missing = false },
    checker = { enabled = false },
    change_detection = { enabled = false },
    readme = { enabled = false },
})
require("lazy").load({ plugins = { "neo-tree.nvim" } })
local position = require("neo-tree.ui.renderer").position
vim.cmd.vsplit()
local closed = vim.api.nvim_get_current_win()
vim.api.nvim_win_close(closed, true)
local ok, err = pcall(position.restore, {
    winid = closed,
    position = { topline = 1, lnum = 1 },
})
if not ok then
    io.stderr:write(tostring(err) .. "\n")
    vim.cmd("cquit 1")
end
local state = {
    winid = vim.api.nvim_get_current_win(),
    position = { topline = 1, lnum = 1 },
}
position.restore(state)
assert(state.position.topline == nil, "Valid-window cursor restoration was bypassed")
print("PASS: Neo-tree skips closed windows and still restores valid windows")
vim.cmd("qa!")
