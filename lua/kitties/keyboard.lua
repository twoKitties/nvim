local M = {}

local layouts = {
    { [[ёйцукенгшщзхъфывапролджэячсмитьбю]], [[`qwertyuiop[]asdfghjkl;'zxcvbnm,.]] },
    { [[ЁЙЦУКЕНГШЩЗХЪФЫВАПРОЛДЖЭЯЧСМИТЬБЮ]], [[~QWERTYUIOP{}ASDFGHJKL:"ZXCVBNM<>]] },
}
local normal_keys = {}
local langmap = {}
for _, layout in ipairs(layouts) do
    local russian, english = unpack(layout)
    langmap[#langmap + 1] = vim.fn.escape(russian, [[;,."|\]])
        .. ";" .. vim.fn.escape(english, [[;,."|\]])
    for index, key in ipairs(vim.fn.split(russian, "\\zs")) do
        normal_keys[key] = english:sub(index, index)
    end
end
M.langmap = table.concat(langmap, ",")

local patched = false
function M.setup_which_key()
    if patched then
        return
    end
    local state = require("which-key.state")
    local getchar = state.getchar
    -- which-key reads raw keys with getcharstr(), which bypasses 'langmap'.
    state.getchar = function()
        local ok, key = getchar()
        local mode = state.state and state.state.mode.mode
        if ok and mode and mode ~= "i" and mode ~= "c" then
            key = normal_keys[key] or key
        end
        return ok, key
    end
    patched = true
end

return M
