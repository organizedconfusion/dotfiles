-- Dumps every gruvbox-material, everforest and catppuccin palette as JSON to $PALETTE_OUT.
-- Usage: PALETTE_OUT=file nvim --headless -u NONE --cmd 'set rtp+=...' +'luafile dump_palettes.lua' +qa
local out = {}
for _, flavour in ipairs { 'latte', 'frappe', 'macchiato', 'mocha' } do
    out['catppuccin-' .. flavour] = require('catppuccin.palettes').get_palette(flavour)
end
for _, mode in ipairs { 'dark', 'light' } do
    vim.o.background = mode
    for _, contrast in ipairs { 'hard', 'medium', 'soft' } do
        for _, fg in ipairs { 'material', 'mix', 'original' } do
            local name = ('gruvbox-material-%s-%s-%s'):format(contrast, mode, fg)
            out[name] = vim.fn['gruvbox_material#get_palette'](contrast, fg, vim.empty_dict())
        end
        local name = ('everforest-%s-%s'):format(contrast, mode)
        out[name] = vim.fn['everforest#get_palette'](contrast, vim.empty_dict())
    end
end
local f = assert(io.open(vim.env.PALETTE_OUT, 'w'))
f:write(vim.json.encode(out))
f:close()
