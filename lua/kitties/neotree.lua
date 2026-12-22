local M = {}
local guarded = false

function M.guard_cursor_restore()
    if guarded then
        return
    end
    local position = require("neo-tree.ui.renderer").position
    local restore = position.restore
    -- WinEnter can run while Nui is closing a tree window.
    position.restore = function(state)
        if not state.winid or not vim.api.nvim_win_is_valid(state.winid) then
            return
        end
        return restore(state)
    end
    guarded = true
end

return M
