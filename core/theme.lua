-- Windows 3.1-inspired StormOS palette.
local Theme = {
    desktop = colors.cyan,
    window = colors.lightGray,
    panel = colors.lightGray,
    panelText = colors.black,
    titleActive = colors.blue,
    titleInactive = colors.gray,
    titleText = colors.white,
    accent = colors.blue,
    border = colors.gray,
    highlight = colors.white,
    shadow = colors.gray,
    button = colors.lightGray,
    buttonText = colors.black,
    buttonBorder = colors.gray,
    success = colors.green,
    warning = colors.orange,
    error = colors.red,
}

local palette = {
    { colors.cyan,       0.00, 0.50, 0.50 },
    { colors.lightGray,  0.75, 0.75, 0.75 },
    { colors.gray,       0.50, 0.50, 0.50 },
    { colors.white,      1.00, 1.00, 1.00 },
    { colors.blue,       0.00, 0.00, 0.50 },
    { colors.lightBlue,  0.00, 0.00, 1.00 },
    { colors.black,      0.00, 0.00, 0.00 },
}

function Theme.applyPalette(output)
    if not output or type(output.setPaletteColor) ~= "function" then
        return false
    end
    for _, entry in ipairs(palette) do
        pcall(output.setPaletteColor, entry[1], entry[2], entry[3], entry[4])
    end
    return true
end

return Theme
