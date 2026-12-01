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
        text = "A modular desktop for CC:Tweaked.\nBuilt with the Basalt GUI framework.",
        foreground = colors.black,
    })

    frame:addLabel({
        x = 2, y = 6, width = width - 3, height = 1,
        text = "Choose an application:",
        foreground = colors.gray,
    })

    local choices = {
        { id = "terminal", text = "Open Terminal" },
        { id = "paint", text = "Open StormPaint" },
        { id = "files", text = "Open File Manager" },
    }

    for index, choice in ipairs(choices) do
        local button = frame:addButton({
            x = 2 + ((index - 1) % 2) * math.floor((width - 4) / 2),
            y = 8 + math.floor((index - 1) / 2) * 2,
            width = math.floor((width - 5) / 2),
            height = 1,
            text = choice.text,
            background = colors.blue,
            foreground = colors.white,
        })
        button:onClick(function()
            ctx.openApp(choice.id)
        end)
    end
end
