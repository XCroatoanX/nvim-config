-- vim.pack.add { { src = "https://github.com/catppuccin/nvim", name = "catppuccin" } }
--
-- vim.pack.add { { src = "https://github.com/Mofiqul/vscode.nvim", name = "vscode" } }
--
vim.pack.add({ "https://github.com/sainnhe/gruvbox-material" })
vim.cmd("packadd! gruvbox-material")
vim.g.gruvbox_material_dim_inactive_windows = 1
vim.g.gruvbox_material_better_performance = 1
vim.cmd.colorscheme("gruvbox-material")


vim.pack.add({ "https://github.com/nvim-lualine/lualine.nvim" })
require("lualine").setup({
    options = { theme = "gruvbox-material" },
    sections = {
        lualine_z = {
            "location",
            {
                require("opencode").statusline,
            },
        },
    },
})
vim.pack.add({ "https://github.com/mawkler/modicator.nvim" })
require("modicator").setup({
    show_warnings = false,
    highlights = { defaults = { bold = true } },
})
vim.pack.add({ "https://github.com/sphamba/smear-cursor.nvim" })
require("smear_cursor").setup({})
vim.pack.add({ "https://github.com/rachartier/tiny-glimmer.nvim" })
require("tiny-glimmer").setup()
vim.pack.add({ "https://github.com/folke/which-key.nvim" })
require("which-key").setup({})
vim.keymap.set("n", "<leader>?", function()
    require("which-key").show({ global = false })
end, { desc = "Buffer Local Keymaps (which-key)" })

-- pack-ui.nvim: floating UI for the native vim.pack manager.
-- Registers a which-key menu under the <leader>p prefix:
--   <leader>ps -> :PackStatus    (read-only overview of all plugins)
--   <leader>pU -> :PackUpdateAll (apply every available update)
require("pack_ui").setup()

vim.pack.add({ "https://github.com/rcarriga/nvim-notify" })

vim.pack.add({ "https://github.com/folke/noice.nvim" })

vim.pack.add({ "https://github.com/mihovilrak/scroll.nvim" })


require("noice").setup({
    lsp = {
        override = {
            ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
            ["vim.lsp.util.stylize_markdown"] = true,
            ["cmp.entry.get_documentation"] = true,
        },
    },
    presets = {
        bottom_search = true,
        command_palette = true,
        long_message_to_split = true,
        inc_rename = false,
        lsp_doc_border = false,
    },
})
