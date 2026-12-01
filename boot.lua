-- StormOS boot splash.
-- Uses CC: Graphics when available, otherwise a text-mode fallback.

local function drawTextSplash()
    term.setCursorBlink(false)
    term.setBackgroundColor(colors.black)
    term.setTextColor(colors.white)
    term.clear()

    local width, height = term.getSize()
    local function centered(y, text, colour)
        local x = math.max(1, math.floor((width - #text) / 2) + 1)
        term.setCursorPos(x, y)
        if colour then term.setTextColor(colour) end
        write(text)
    end

    centered(math.max(2, math.floor(height * 0.35)), "STORMOS", colors.white)
    centered(math.max(3, math.floor(height * 0.35) + 2), "Starting system...", colors.lightBlue)

    local barWidth = math.max(8, math.min(28, width - 8))
    local startX = math.floor((width - barWidth) / 2) + 1
    local barY = math.min(height - 2, math.floor(height * 0.65))
    local steps = 25

    for step = 1, steps do
        term.setCursorPos(startX, barY)
        term.setTextColor(colors.gray)
        write("[" .. string.rep("-", barWidth) .. "]")

        local filled = math.floor(barWidth * step / steps)
        term.setCursorPos(startX + 1, barY)
        term.setTextColor(colors.cyan)
        write(string.rep("#", filled))

        sleep(0.2)
    end

    term.setBackgroundColor(colors.black)
    term.setTextColor(colors.white)
    term.clear()
end

local FONT = {
    S = { "01111", "10000", "10000", "01110", "00001", "00001", "11110" },
    T = { "11111", "00100", "00100", "00100", "00100", "00100", "00100" },
    O = { "01110", "10001", "10001", "10001", "10001", "10001", "01110" },
    R = { "11110", "10001", "10001", "11110", "10100", "10010", "10001" },
    M = { "10001", "11011", "10101", "10101", "10001", "10001", "10001" },
}

local function drawGraphicsSplash()
    if type(term.setGraphicsMode) ~= "function"
        or type(term.drawPixels) ~= "function"
        or type(term.setPixel) ~= "function" then
        return false
    end

    local ok = pcall(function()
        term.setGraphicsMode(1)
        local width, height = term.getSize(1)
        if not width or not height or width < 80 or height < 50 then
            error("Graphics terminal is too small")
        end

        local function rect(x, y, w, h, colour)
            if w > 0 and h > 0 then
                term.drawPixels(x, y, colour, w, h)
            end
        end

        rect(0, 0, width, height, colors.blue)

        local panelW = math.floor(width * 0.72)
        local panelH = math.floor(height * 0.62)
        local panelX = math.floor((width - panelW) / 2)
        local panelY = math.floor((height - panelH) / 2)

        rect(panelX - 2, panelY - 2, panelW + 4, panelH + 4, colors.black)
        rect(panelX, panelY, panelW, panelH, colors.lightBlue)
        rect(panelX, panelY, panelW, 5, colors.blue)
        rect(panelX, panelY + panelH - 2, panelW, 2, colors.gray)

        local scale = math.max(1, math.min(5, math.floor(math.min((panelW - 20) / 41, (panelH - 20) / 7))))
        local title = "STORMOS"
        local titleWidth = (#title * 6 - 1) * scale
        local titleX = math.floor((width - titleWidth) / 2)
        local titleY = panelY + math.floor(panelH * 0.24)

        local function drawLetter(letter, x, y)
            local pattern = FONT[letter]
            if not pattern then return end
            for py = 1, 7 do
                for px = 1, 5 do
                    if pattern[py]:sub(px, px) == "1" then
                        rect(x + (px - 1) * scale, y + (py - 1) * scale, scale, scale, colors.white)
                    end
                end
            end
        end

        for index = 1, #title do
            local letter = title:sub(index, index)
            drawLetter(letter, titleX + (index - 1) * 6 * scale, titleY)
        end

        local dividerY = panelY + math.floor(panelH * 0.56)
        rect(panelX + 18, dividerY, panelW - 36, 1, colors.white)

        local barW = math.floor(panelW * 0.58)
        local barH = math.max(8, math.floor(height * 0.045))
        local barX = math.floor((width - barW) / 2)
        local barY = panelY + math.floor(panelH * 0.72)

        rect(barX - 2, barY - 2, barW + 4, barH + 4, colors.white)
        rect(barX, barY, barW, barH, colors.gray)

        for step = 1, 50 do
            local filled = math.floor((barW - 4) * step / 50)
            rect(barX + 2, barY + 2, barW - 4, barH - 4, colors.gray)
            rect(barX + 2, barY + 2, filled, barH - 4, colors.cyan)
            sleep(0.1)
        end

        term.setGraphicsMode(false)
        term.setBackgroundColor(colors.black)
        term.setTextColor(colors.white)
        term.clear()
    end)

    if not ok then
        pcall(term.setGraphicsMode, false)
        return false
    end

    return true
end

if not drawGraphicsSplash() then
    drawTextSplash()
end
