return function(ctx)
    local frame = ctx.frame
    local width = frame:getWidth()

    frame:addLabel({
        x = 2, y = 1, width = width - 3, height = 1,
        text = "StormOS System Information",
        foreground = colors.blue,
    })

    local lines = {
        { "StormOS", colors.blue },
        { "Personal Computer Environment", colors.black },
        { "Version: development build", colors.black },
        { "GUI framework: Basalt 2.5", colors.black },
        { "Platform: CC:Tweaked / CraftOS", colors.black },
        { "Applications: /StormOS/modules/", colors.gray },
    }

    for index, entry in ipairs(lines) do
        frame:addLabel({
            x = 2, y = index + 2,
            width = width - 3, height = 1,
            text = entry[1],
            foreground = entry[2],
        })
    end

    local close = frame:addButton({
        x = math.max(2, width - 12), y = math.max(2, frame:getHeight() - 1),
        width = 10, height = 1,
        text = "Close",
        background = colors.lightGray,
        foreground = colors.black,
    })
    close:onClick(function() ctx.closeApp("about") end)
end
