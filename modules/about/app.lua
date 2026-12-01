return function(ctx)
    local frame = ctx.frame
    local width = frame:getWidth()
    local lines = {
        { "StormOS", colors.blue },
        { "Personal Computer Environment", colors.black },
        { "Version: development", colors.black },
        { "GUI: Basalt 2.5", colors.black },
        { "Runtime: CC:Tweaked", colors.black },
        { "Modules: /modules/", colors.gray },
    }

    for index, entry in ipairs(lines) do
        frame:addLabel({
            x = 2, y = index + 1, width = width - 3, height = 1,
            text = entry[1],
            foreground = entry[2],
        })
    end
end
