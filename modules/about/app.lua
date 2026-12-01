return function(ctx)
    local frame = ctx.frame
    local width = frame:getWidth()
    local lines = {
        { "StormOS", colors.blue },
        { "Personal Computer Environment", colors.black },
        { "Version: development build", colors.black },
        { "GUI: Basalt 2.5", colors.black },
        { "Runtime: CC:Tweaked / CraftOS", colors.black },
        { "Applications are loaded from /modules.", colors.gray },
        { "Basalt is distributed under the MIT License.", colors.gray },
    }

    for index, entry in ipairs(lines) do
        frame:addLabel({
            x = 2, y = index + 1, width = width - 3, height = 1,
            text = entry[1],
            foreground = entry[2],
        })
    end
end
