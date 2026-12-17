function Colors(color)
    vim.cmd.colorscheme(color or "rose-pine")
end

local function apply_shared_highlights()
    vim.api.nvim_set_hl(0, "ColorColumn", { bg = "#403d52" })
    vim.api.nvim_set_hl(0, "Visual", { bg = "#908caa", fg = "#191724" })
    vim.api.nvim_set_hl(0, "NormalFloat", { bg = "#1f1d2e", fg = "#e0def4" })
    vim.api.nvim_set_hl(0, "FloatBorder", { bg = "#1f1d2e", fg = "#6e6a86" })

    -- Use Rose Pine's severity colors only in diagnostic floats.
    vim.api.nvim_set_hl(0, "DiagnosticFloatingError", { fg = "#eb6f92" })
    vim.api.nvim_set_hl(0, "DiagnosticFloatingWarn", { fg = "#f6c177" })
    vim.api.nvim_set_hl(0, "DiagnosticFloatingInfo", { fg = "#9ccfd8" })
    vim.api.nvim_set_hl(0, "DiagnosticFloatingHint", { fg = "#c4a7e7" })
end

return {

    {
        "erikbackman/brightburn.vim",
    },

    {
        "ellisonleao/gruvbox.nvim",
        name = "gruvbox",
        config = function()
            require("gruvbox").setup({
                terminal_colors = true, -- add neovim terminal colors
                undercurl = true,
                underline = false,
                bold = true,
                italic = {
                    strings = false,
                    emphasis = false,
                    comments = false,
                    operators = false,
                    folds = false,
                },
                strikethrough = true,
                invert_selection = false,
                invert_signs = false,
                invert_tabline = false,
                invert_intend_guides = false,
                inverse = true, -- invert background for search, diffs, statuslines and errors
                contrast = "", -- can be "hard", "soft" or empty string
                palette_overrides = {},
                overrides = {},
                dim_inactive = false,
                transparent_mode = false,
            })
        end,
    },


    {
        "folke/tokyonight.nvim",
        config = function()
            require("tokyonight").setup({
                -- your configuration comes here
                -- or leave it empty to use the default settings
                style = "storm", -- The theme comes in three styles, `storm`, `moon`, a darker variant `night` and `day`
                transparent = true, -- Enable this to disable setting the background color
                terminal_colors = true, -- Configure the colors used when opening a `:terminal` in Neovim
                on_highlights = function(hl)
                    -- Keep unused variables and parameters dim but readable.
                    hl.DiagnosticUnnecessary = { fg = "#8993b6" }
                end,
                styles = {
                    -- Style to be applied to different syntax groups
                    -- Value is any valid attr-list value for `:help nvim_set_hl`
                    comments = { italic = false },
                    keywords = { italic = false },
                    -- Background styles. Can be "dark", "transparent" or "normal"
                    sidebars = "dark", -- style for sidebars, see below
                    floats = "dark", -- style for floating windows
                },
            })
        end
    },

    {
        "rose-pine/neovim",
        name = "rose-pine",
        config = function()
            require('rose-pine').setup({
                disable_background = true,
                styles = {
                    italic = false
                }
            })

            local group = vim.api.nvim_create_augroup("OmColorscheme", { clear = true })

            vim.api.nvim_create_autocmd("ColorScheme", {
                group = group,
                pattern = { "rose-pine", "tokyonight*" },
                callback = apply_shared_highlights,
            })
            Colors()

            vim.api.nvim_create_autocmd("BufEnter", {
                group = group,
                nested = true, -- Let ColorScheme hooks restore plugin highlights.
                callback = function(args)
                    -- Floating windows (e.g. LSP hover) inherit the current theme.
                    if vim.api.nvim_win_get_config(0).relative ~= "" then
                        return
                    end

                    local scheme = args.file:match("%.zig$") and "tokyonight" or "rose-pine"
                    if not vim.startswith(vim.g.colors_name or "", scheme) then
                        Colors(scheme)
                    end
                end,
            })
        end
    },

}
