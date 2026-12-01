-- StormOS boot entry point.
-- Keep loading explicit: CC:Tweaked exposes require(), but package may not
-- be present in the global environment. dofile() avoids package.path entirely.
local ROOT = rawget(_G, "STORMOS_ROOT") or "/StormOS"

local function centered(terminal, y, text, foreground, background)
    local width = terminal.getSize()
    local x = math.max(1, math.floor((width - #text) / 2) + 1)
    terminal.setCursorPos(x, y)
    if foreground then terminal.setTextColor(foreground) end
    if background then terminal.setBackgroundColor(background) end
    terminal.write(text)
end

local function bootSplash()
    local terminal = term.current()
    local width, height = terminal.getSize()
    terminal.setCursorBlink(false)
    terminal.setBackgroundColor(colors.black)
    terminal.setTextColor(colors.white)
    terminal.clear()

    centered(terminal, math.max(2, math.floor(height / 2) - 2), "STORMOS", colors.white, colors.black)
    centered(terminal, math.max(3, math.floor(height / 2)), "PERSONAL COMPUTER ENVIRONMENT", colors.lightBlue, colors.black)

    local barWidth = math.max(8, math.min(28, width - 8))
    local startX = math.floor((width - barWidth) / 2) + 1
    local y = math.min(height - 2, math.floor(height / 2) + 3)
    terminal.setCursorPos(startX, y)
    terminal.setTextColor(colors.gray)
    terminal.write("[" .. string.rep("-", barWidth) .. "]")

    for step = 1, barWidth do
        terminal.setCursorPos(startX + step, y)
        terminal.setTextColor(colors.cyan)
        terminal.write("#")
        sleep(0.025)
    end

    sleep(0.15)
    terminal.setBackgroundColor(colors.black)
    terminal.clear()
end

local function showFatal(message)
    local terminal = term.current()
    terminal.setBackgroundColor(colors.black)
    terminal.setTextColor(colors.white)
    terminal.clear()
    terminal.setCursorPos(2, 2)
    terminal.setTextColor(colors.red)
    print("StormOS startup error")
    terminal.setTextColor(colors.white)
    print(tostring(message))
    print("")
    print("Check the installation and Basalt library.")
    print("Press any key to return to CraftOS.")
    os.pullEvent("key")
end

local ok, err = pcall(function()
    bootSplash()

    -- Basalt's minified build is a self-contained module file.
    -- Loading it with dofile avoids relying on the global package table.
    local basaltPath = fs.combine(ROOT, "lib/basalt.lua")
    if not fs.exists(basaltPath) then
        error("Basalt library not found at " .. basaltPath .. ". Run the StormOS installer again.")
    end
    local basalt = dofile(basaltPath)
    if type(basalt) ~= "table" or type(basalt.getMainFrame) ~= "function" then
        error("Basalt did not return a valid library table.")
    end

    -- StormOS core modules are also loaded by absolute path. This makes boot
    -- independent of package.path and of the directory CraftOS started in.
    local desktopPath = fs.combine(ROOT, "core/desktop.lua")
    local desktop = dofile(desktopPath)
    if type(desktop) ~= "table" or type(desktop.start) ~= "function" then
        error("StormOS desktop module is invalid.")
    end

    desktop.start({
        root = ROOT,
        basalt = basalt,
    })
end)

if not ok then showFatal(err) end
