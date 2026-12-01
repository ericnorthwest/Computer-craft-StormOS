return function(ctx)
    local frame = ctx.frame
    local width, height = frame:getWidth(), frame:getHeight()

    local palette = {
        colors.white, colors.orange, colors.magenta, colors.lightBlue,
        colors.yellow, colors.lime, colors.pink, colors.gray,
        colors.lightGray, colors.cyan, colors.purple, colors.blue,
        colors.brown, colors.green, colors.red, colors.black,
    }

    local selected = colors.cyan
    local status = frame:addLabel({
        x = 2, y = 1, width = width - 3, height = 1,
        text = "StormPaint - choose a color, then click a cell.",
        foreground = colors.blue,
    })

    local cells = {}
    local paletteButtons = {}

    local function setSelected(color)
        selected = color
        status.text = "Selected color: " .. tostring(color)
        for index, button in ipairs(paletteButtons) do
            button.text = (palette[index] == selected) and "*" or " "
        end
    end

    for index, color in ipairs(palette) do
        local column = (index - 1) % 8
        local row = math.floor((index - 1) / 8)
        local button = frame:addButton({
            x = 2 + column * 4,
            y = 3 + row * 2,
            width = 3,
            height = 1,
            text = " ",
            background = color,
            foreground = colors.black,
        })
        button:onClick(function()
            setSelected(color)
        end)
        table.insert(paletteButtons, button)
    end

    local columns = math.max(4, math.min(10, math.floor((width - 3) / 3)))
    local rows = math.max(2, math.min(5, height - 7))
    for row = 1, rows do
        for column = 1, columns do
            local cell = frame:addButton({
                x = 2 + (column - 1) * 3,
                y = 7 + row,
                width = 2,
                height = 1,
                text = " ",
                background = colors.black,
                foreground = colors.white,
            })
            cell:onClick(function(self)
                self.background = selected
            end)
            table.insert(cells, cell)
        end
    end

    local clear = frame:addButton({
        x = math.max(2, width - 9),
        y = 3,
        width = 8,
        height = 1,
        text = "Clear",
        background = colors.gray,
        foreground = colors.black,
    })
    clear:onClick(function()
        for _, cell in ipairs(cells) do
            cell.background = colors.black
        end
        status.text = "Canvas cleared."
    end)
end
