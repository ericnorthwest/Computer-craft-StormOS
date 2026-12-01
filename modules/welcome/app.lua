return function(ctx)
    local frame = ctx.frame
    local width = frame:getWidth()

    frame:addLabel({
        x = 2, y = 1, width = width - 3, height = 1,
        text = "Welcome to StormOS",
        foreground = colors.blue,
    })
    frame:addLabel({
        x = 2, y = 3, width = width - 3, height = 2,
        text = "A modular desktop for CC:Tweaked.\nSelect a program from the Main group.",
        foreground = colors.black,
    })
    frame:addLabel({
        x = 2, y = 6, width = width - 3, height = 1,
        text = "GUI framework: Basalt 2.5",
        foreground = colors.gray,
    })
    local button = frame:addButton({
        x = 2, y = 8, width = math.min(18, width - 3), height = 1,
        text = "Open Terminal",
        background = colors.gray,
        foreground = colors.black,
    })
    button:addBorder(colors.gray)
    button:onClick(function() ctx.openApp("terminal") end)
end
