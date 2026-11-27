-- [[ Colorscheme ]]

vim.opt.termguicolors = true

-- The active theme lives in ~/.config/theme/current and is changed with the `theme` command.
-- Names: catppuccin-<flavour> | gruvbox-material-<contrast>-<mode>-<foreground> | everforest-<contrast>-<mode>
local theme_file = vim.fn.fnamemodify(vim.fn.stdpath 'config', ':h') .. '/theme/current'
local theme = 'catppuccin-frappe'
if vim.fn.filereadable(theme_file) == 1 then
    theme = vim.trim(vim.fn.readfile(theme_file)[1] or '')
end

local scheme, background
local contrast, mode, foreground
if theme:match '^catppuccin%-' then
    scheme = theme
    background = theme == 'catppuccin-latte' and 'light' or 'dark'
elseif theme:match '^gruvbox%-material%-' then
    contrast, mode, foreground = theme:match '^gruvbox%-material%-(%a+)%-(%a+)%-(%a+)$'
    scheme = 'gruvbox-material'
elseif theme:match '^everforest%-' then
    contrast, mode = theme:match '^everforest%-(%a+)%-(%a+)$'
    scheme = 'everforest'
end
if not scheme or not (background or mode) then
    vim.notify('Unknown theme "' .. theme .. '", falling back to retrobox', vim.log.levels.WARN)
    scheme, background = 'retrobox', 'dark'
end
vim.opt.background = background or mode

-- The 'auto' flavour follows 'background'
require('catppuccin').setup {
    flavour = 'auto',
    lsp_styles = {
        underlines = {
            errors = { 'undercurl' },
            hints = { 'undercurl' },
            warnings = { 'undercurl' },
            information = { 'undercurl' },
            ok = { 'undercurl' },
        },
    },
    auto_integrations = true,
}

-- gruvbox-material and everforest are configured through globals, which must be set before loading
vim.g.gruvbox_material_background = contrast -- 'soft' | 'medium' | 'hard'
vim.g.gruvbox_material_foreground = foreground -- 'material' | 'mix' | 'original'
vim.g.everforest_background = contrast -- 'soft' | 'medium' | 'hard'
-- Italics only for comments: the global switch covers everything else
vim.g.gruvbox_material_enable_italic = false
vim.g.gruvbox_material_disable_italic_comment = false
vim.g.gruvbox_material_better_performance = true
vim.g.everforest_enable_italic = false
vim.g.everforest_disable_italic_comment = false
vim.g.everforest_better_performance = true

-- Float body, border and titles share one bg: the darker bg_dim of gruvbox-material and
-- everforest (follows the soft/medium/hard setting), or transparent for other schemes
vim.api.nvim_create_autocmd('ColorScheme', {
    group = vim.api.nvim_create_augroup('float_bg', { clear = true }),
    callback = function()
        local float_bg = 'NONE'
        local name = vim.g.colors_name
        if name == 'gruvbox-material' then
            local palette = vim.fn['gruvbox_material#get_palette'](
                vim.g.gruvbox_material_background,
                vim.g.gruvbox_material_foreground,
                vim.empty_dict()
            )
            float_bg = palette.bg_dim[1]
        elseif name == 'everforest' then
            local palette = vim.fn['everforest#get_palette'](vim.g.everforest_background, vim.empty_dict())
            float_bg = palette.bg_dim[1]
        end
        local groups = {
            'NormalFloat',
            'FloatBorder',
            'FloatTitle',
            'MiniFilesTitle',
            'MiniFilesTitleFocused',
            'MiniPickBorderText',
            'MiniPickBorderBusy',
            'MiniPickPrompt',
            'MiniPickPromptPrefix',
            'MiniPickPromptCaret',
        }
        -- Popup menu (right-click, completion) matches the float bg in these dark schemes only
        local dim_menu = (name == 'gruvbox-material' or name == 'everforest') and vim.o.background == 'dark'
        if dim_menu then
            vim.list_extend(groups, { 'Pmenu', 'PmenuKind', 'PmenuExtra', 'PmenuSbar' })
        end
        for _, name in ipairs(groups) do
            local hl = vim.api.nvim_get_hl(0, { name = name, link = false })
            vim.api.nvim_set_hl(0, name, vim.tbl_extend('force', hl, { bg = float_bg }))
        end
    end,
})

-- Replace the default bright DiffChange/DiffText with a muted blue, blended into the background
-- like the scheme's own add/delete backgrounds
local function blend(fg, bg, ratio)
    local function channels(hex)
        return tonumber(hex:sub(2, 3), 16), tonumber(hex:sub(4, 5), 16), tonumber(hex:sub(6, 7), 16)
    end
    local fr, fg_, fb = channels(fg)
    local br, bg_, bb = channels(bg)
    local function mix(f, b)
        return math.floor(f * ratio + b * (1 - ratio) + 0.5)
    end
    return ('#%02x%02x%02x'):format(mix(fr, br), mix(fg_, bg_), mix(fb, bb))
end

vim.api.nvim_create_autocmd('ColorScheme', {
    group = vim.api.nvim_create_augroup('diff_change_bg', { clear = true }),
    callback = function()
        local name = vim.g.colors_name
        local blue, bg, diff_change
        if name == 'gruvbox-material' then
            local palette = vim.fn['gruvbox_material#get_palette'](
                vim.g.gruvbox_material_background,
                vim.g.gruvbox_material_foreground,
                vim.empty_dict()
            )
            blue, bg = palette.blue[1], palette.bg0[1]
            -- The plain blue is teal and blends to grey, so dark modes start from gruvbox's own
            -- diff blue (the light one is greenish)
            if vim.o.background == 'dark' then
                diff_change = palette.bg_diff_blue[1]
            end
        elseif name == 'everforest' then
            local palette = vim.fn['everforest#get_palette'](vim.g.everforest_background, vim.empty_dict())
            blue, bg = palette.blue[1], palette.bg0[1]
        elseif name and name:match '^catppuccin' then
            local palette = require('catppuccin.palettes').get_palette()
            blue, bg = palette.blue, palette.base
        else
            return
        end
        local text_base = diff_change or bg
        diff_change = diff_change or blend(blue, bg, 0.2)
        vim.api.nvim_set_hl(0, 'DiffChange', { bg = diff_change })
        vim.api.nvim_set_hl(0, 'DiffText', { bg = blend(blue, text_base, 0.35) })
    end,
})

vim.cmd.colorscheme(scheme)
