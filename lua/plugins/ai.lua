vim.pack.add({ "https://github.com/nickjvandyke/opencode.nvim" })

require("snacks").setup({
    input = {
        enabled = true,
        win = {
            border = "rounded",
        },
    },
    terminal = {},
    picker = {
        enabled = true,
        win = {
            input = {
                keys = {
                    ["<a-o>"] = { "opencode_send", mode = { "n", "i" } },
                },
            },
        },
        actions = {
            opencode_send = function(picker) ---@param picker snacks.Picker
                local items = vim.tbl_map(function(item) ---@param item snacks.picker.Item
                    return item.file
                        and require("opencode").format({ path = item.file, from = item.pos, to = item.end_pos })
                        or item.text
                end, picker:selected({ fallback = true }))

                require("opencode").prompt(table.concat(items, ", ") .. " ")
            end,
        },
    },
})

local opencode_cmd = 'opencode'
---@type snacks.terminal.Opts
local snacks_terminal_opts = {
    win = {
        position = 'right',
        enter = false,
    },
}

---@type opencode.Opts
vim.g.opencode_opts = {
    server = {
        start = function()
            require('snacks.terminal').open(opencode_cmd, snacks_terminal_opts)
        end,
    },
}

-- Can also leverage toggle functionality.
-- If you use <leader> here, remove 't' — otherwise Neovim will add input delay to your <leader> when typing in the terminal to watch for the mapping.
vim.keymap.set({ 'n', 't' }, '<C-.>', function()
    require('snacks.terminal').toggle(opencode_cmd, snacks_terminal_opts)
end, { desc = 'Toggle OpenCode' })

-- Optionally show the terminal when OpenCode starts executing
vim.api.nvim_create_autocmd('User', {
    pattern = { 'OpencodeEvent:session.execution.started' },
    callback = function()
        local win = require('snacks.terminal').get(opencode_cmd, { create = false })
        if win then
            win:show()
        end
    end,
})
vim.opt.autoread = true


vim.keymap.set({ "n", "x" }, "<C-a>", function() require("opencode").ask("@this: ") end, { desc = "Ask OpenCode…" })
vim.keymap.set({ "n", "x" }, "<C-x>", function() require("opencode").select() end, { desc = "Select OpenCode…" })
vim.keymap.set({ "n", "x" }, "go", function() return require("opencode").operator("@this") end,
    { desc = "Send range to OpenCode", expr = true })
vim.keymap.set({ "n" }, "goo", function() return require("opencode").operator("@this") .. "_" end,
    { desc = "Send line to OpenCode", expr = true })
