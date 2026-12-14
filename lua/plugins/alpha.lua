-- alpha-nvim: greeter / dashboard page
-- https://github.com/goolord/alpha-nvim

vim.pack.add({ "https://github.com/goolord/alpha-nvim" })
-- alpha-ascii.nvim: swaps the header for colored image art (made with img2art)
-- https://github.com/nhattVim/alpha-ascii.nvim
vim.pack.add({ "https://github.com/nhattVim/alpha-ascii.nvim" })

local alpha = require("alpha")
local dashboard = require("alpha.themes.dashboard")
local projects = require("config.projects")

-- gruvbox-material (dark) palette, used for the dashboard highlights
local palette = {
    red = "#ea6962",
    orange = "#e78a4e",
    yellow = "#d8a657",
    green = "#a9b665",
    aqua = "#89b482",
    blue = "#7daea3",
    fg0 = "#d4be98",
    grey = "#928374",
}

-- ---------------------------------------------------------------------------
-- Header: nvim logo, one color per line
-- (red -> orange -> yellow -> green -> aqua -> blue)
-- ---------------------------------------------------------------------------
dashboard.section.header.val = {
    "    ███╗   ██╗██╗   ██╗██╗███╗   ███╗    ",
    "    ████╗  ██║██║   ██║██║████╗ ████║    ",
    "    ██╔██╗ ██║██║   ██║██║██╔████╔██║    ",
    "    ██║╚██╗██║╚██╗ ██╔╝██║██║╚██╔╝██║    ",
    "    ██║ ╚████║ ╚████╔╝ ██║██║ ╚═╝ ██║    ",
    "    ╚═╝  ╚═══╝  ╚═══╝  ╚═╝╚═╝     ╚═╝    ",
}
dashboard.section.header.opts.hl = {
    { { "AlphaHeader1", 0, -1 } },
    { { "AlphaHeader2", 0, -1 } },
    { { "AlphaHeader3", 0, -1 } },
    { { "AlphaHeader4", 0, -1 } },
    { { "AlphaHeader5", 0, -1 } },
    { { "AlphaHeader6", 0, -1 } },
}

-- ---------------------------------------------------------------------------
-- Menu: wired to the keybindings this config already ships
-- ---------------------------------------------------------------------------
dashboard.section.buttons.val = {
    dashboard.button("f", "󰈞  Find file", "<cmd>Telescope find_files<CR>"),
    dashboard.button("r", "󰊄  Recent files", "<cmd>Telescope oldfiles<CR>"),
    dashboard.button("g", "󰈬  Live grep", "<cmd>Telescope live_grep<CR>"),
    dashboard.button("n", "  New file", ":ene <BAR> startinsert <CR>"),
    dashboard.button("o", "󰉖  Open project", "<cmd>lua require('config.projects').pick()<CR>"),
    dashboard.button("p", "󰏖  Manage plugins", "<cmd>PackStatus<CR>"),
    dashboard.button("h", "󰋩  Change header image", "<cmd>AlphaAsciiNext<CR>"),
    dashboard.button("q", "󰅚  Quit", ":qa<CR>"),
}
for _, btn in ipairs(dashboard.section.buttons.val) do
    btn.opts.hl_shortcut = "AlphaShortcut"
    -- Section-scoped highlight (label only) so the orange shortcut stays visible
    btn.opts.hl = { { "AlphaButtons", 0, -1 } }
end

-- ---------------------------------------------------------------------------
-- Footer: version + hostname
-- ---------------------------------------------------------------------------
local version = "v" .. vim.version().major .. "." .. vim.version().minor .. "." .. vim.version().patch
dashboard.section.footer.val = "Neovim " .. version .. "  ·  " .. vim.fn.hostname()
dashboard.section.footer.opts.hl = "AlphaFooter"

-- ---------------------------------------------------------------------------
-- Recent projects (IDE-style): folder icon + name, shortcut 1..n opens it
-- ---------------------------------------------------------------------------
local function project_icon(path)
    local name = vim.fn.fnamemodify(path, ":t")
    local ok, devicons = pcall(require, "nvim-web-devicons")
    if ok then
        local icon, hl = devicons.get_icon(name, "", { default = true })
        if icon and hl then
            local default = devicons.get_default_icon()
            if icon ~= default.icon then
                return icon, hl
            end
        end
    end
    return "󰉋", "AlphaProjectIcon"
end

local function make_project_button(ix, path)
    local icon, icon_hl = project_icon(path)
    local label = icon .. "  " .. vim.fn.fnamemodify(path, ":t")
    local hl = {
        { icon_hl, 0, #icon },
        { "AlphaProject", #icon + 2, -1 },
    }
    local opts = {
        position = "center",
        shortcut = tostring(ix),
        cursor = 3,
        width = 60,
        align_shortcut = "right",
        hl_shortcut = "AlphaProjectKey",
        hl = hl,
        keymap = {
            "n",
            tostring(ix),
            function()
                projects.open(path)
            end,
            { noremap = true, silent = true, nowait = true },
        },
    }
    return {
        type = "button",
        val = label,
        on_press = function()
            vim.api.nvim_feedkeys(tostring(ix), "t", false)
        end,
        opts = opts,
    }
end

dashboard.section.projects = {
    type = "group",
    opts = { spacing = 1 },
    val = function()
        local list = projects.list(6)
        if #list == 0 then
            return {}
        end
        local elements = {
            { type = "text", val = "Recent Projects", opts = { position = "center", hl = "AlphaHeading" } },
        }
        for ix, path in ipairs(list) do
            elements[#elements + 1] = make_project_button(ix, path)
        end
        return elements
    end,
}

-- A little breathing room at the top of the greeter
dashboard.config.layout = {
    { type = "padding", val = 2 },
    dashboard.section.header, -- slot 2: replaced by alpha-ascii below
    { type = "padding", val = 2 },
    dashboard.section.buttons,
    { type = "padding", val = 2 },
    dashboard.section.projects,
    dashboard.section.footer,
}

-- Highlights are applied right before the first draw, so they survive the
-- colorscheme that gets loaded during startup.
dashboard.config.opts.setup = function()
    vim.api.nvim_set_hl(0, "AlphaHeader1", { fg = palette.red })
    vim.api.nvim_set_hl(0, "AlphaHeader2", { fg = palette.orange })
    vim.api.nvim_set_hl(0, "AlphaHeader3", { fg = palette.yellow })
    vim.api.nvim_set_hl(0, "AlphaHeader4", { fg = palette.green })
    vim.api.nvim_set_hl(0, "AlphaHeader5", { fg = palette.aqua })
    vim.api.nvim_set_hl(0, "AlphaHeader6", { fg = palette.blue })
    vim.api.nvim_set_hl(0, "AlphaShortcut", { fg = palette.orange, bold = true })
    vim.api.nvim_set_hl(0, "AlphaButtons", { fg = palette.fg0 })
    vim.api.nvim_set_hl(0, "AlphaFooter", { fg = palette.grey })
    vim.api.nvim_set_hl(0, "AlphaHeading", { fg = palette.grey, bold = true })
    vim.api.nvim_set_hl(0, "AlphaProject", { fg = palette.fg0 })
    vim.api.nvim_set_hl(0, "AlphaProjectKey", { fg = palette.blue })
    vim.api.nvim_set_hl(0, "AlphaProjectIcon", { fg = palette.yellow })
end

-- Image header: picks a random art file from ~/.config/nvim/ascii and puts it
-- in layout slot 2. If none load, the nvim logo above stays as the fallback.
require("alpha_ascii").setup({
    header = "random",
    use_default = false,
    user_path = vim.fn.stdpath("config") .. "/ascii",
})

alpha.setup(dashboard.config)

-- <leader>ah on the dashboard cycles to the next header image
vim.api.nvim_create_autocmd("FileType", {
    pattern = "alpha",
    callback = function(ev)
        vim.keymap.set("n", "<leader>ah", "<cmd>AlphaAsciiNext<CR>", { buffer = ev.buf, desc = "Next header image" })
    end,
})
