-- StormOS Program Manager: a cleaner Windows 3.1-inspired desktop.
-- Basalt 2.5 owns rendering, focus, mouse and monitor-touch routing.
local Desktop = {}

local function addLabel(parent, x, y, width, text, foreground, background)
    return parent:addLabel({
        x = x, y = y, width = width, height = 1,
        text = text, foreground = foreground, background = background,
    })
end

local function shorten(text, width)
    text = tostring(text or "")
    if #text <= width then return text end
    if width <= 1 then return text:sub(1, width) end
    return text:sub(1, width - 1) .. "."
end

local function addBevel(parent, x, y, width, height, highlight, shadow)
    if width < 2 or height < 2 then return end
    -- Four simple Frame strips; compatible with the released Basalt 2.5 API.
    local z = 1
    parent:addFrame({ x = x, y = y, width = width, height = 1, background = highlight, foreground = highlight, z = z })
    parent:addFrame({ x = x, y = y + 1, width = 1, height = height - 1, background = highlight, foreground = highlight, z = z })
    parent:addFrame({ x = x + 1, y = y + height - 1, width = width - 1, height = 1, background = shadow, foreground = shadow, z = z })
    parent:addFrame({ x = x + width - 1, y = y + 1, width = 1, height = height - 2, background = shadow, foreground = shadow, z = z })
end

function Desktop.start(options)
    local rootPath = options.root
    local Theme = dofile(fs.combine(rootPath, "core/theme.lua"))
    local Loader = dofile(fs.combine(rootPath, "core/app_loader.lua"))
    local WindowManager = dofile(fs.combine(rootPath, "core/window_manager.lua"))

    local basalt = options.basalt
    local root = basalt.getMainFrame()
    local width, height = root:getWidth(), root:getHeight()
    local theme = Theme
    Theme.applyPalette(term.current())

    root:setBackground(theme.desktop)
    root:setForeground(colors.white)

    local loader = Loader.new(rootPath)
    local manager = WindowManager.new(root, theme, loader, basalt)

    -- Keep the Program Manager comfortably inside the display instead of
    -- stretching it to every available character cell.
    local managerWidth = math.min(66, math.max(38, width - 6))
    local managerHeight = math.min(22, math.max(12, height - 4))
    managerWidth = math.min(managerWidth, width)
    managerHeight = math.min(managerHeight, height)

    local managerX = math.max(1, math.floor((width - managerWidth) / 2) + 1)
    local managerY = math.max(1, math.floor((height - managerHeight) / 2) + 1)

    local shadow = root:addFrame({
        x = math.min(width - managerWidth + 1, managerX + 1),
        y = math.min(height - managerHeight + 1, managerY + 1),
        width = managerWidth,
        height = managerHeight,
        background = theme.shadow,
        foreground = theme.shadow,
        z = 4,
    })

    local program = root:addFrame({
        x = managerX, y = managerY,
        width = managerWidth, height = managerHeight,
        background = theme.window,
        foreground = theme.panelText,
        z = 5,
        draggable = true,
        draggingMap = {
            { x = 2, y = 2, width = math.max(1, managerWidth - 5), height = 1 },
        },
    })
    addBevel(program, 1, 1, managerWidth, managerHeight, theme.highlight, theme.shadow)

    -- Title bar and classic menu row.
    program:addLabel({
        x = 2, y = 2, width = managerWidth - 3, height = 1,
        text = " StormOS - Program Manager",
        foreground = theme.titleText,
        background = theme.titleActive,
    })

    local menuBar = program:addFrame({
        x = 2, y = 3, width = managerWidth - 2, height = 1,
        background = theme.window,
        foreground = theme.panelText,
        z = 6,
    })

    -- Recessed program group.
    local group = program:addFrame({
        x = 2, y = 5,
        width = managerWidth - 4,
        height = managerHeight - 7,
        background = theme.window,
        foreground = theme.panelText,
        z = 6,
    })
    addBevel(group, 1, 1, group:getWidth(), group:getHeight(), theme.highlight, theme.shadow)
    addLabel(group, 2, 2, group:getWidth() - 3, "Main", theme.titleText, theme.titleInactive)

    local apps = loader:list()
    local status = addLabel(
        program, 2, managerHeight - 1, managerWidth - 4,
        " " .. tostring(#apps) .. " programs     Select a program to open",
        theme.panelText, theme.window
    )

    local menuPopup
    local function closePopup()
        if menuPopup then
            menuPopup:destroy()
            menuPopup = nil
        end
    end

    local function openApp(id)
        closePopup()
        local ok, err = manager:open(id)
        if ok then
            local app = loader:get(id)
            status.text = " " .. ((app and app.name) or id) .. " is running."
        else
            status.text = " Unable to open " .. tostring(id) .. ": " .. tostring(err)
        end
    end

    local function showPopup(x, entries)
        closePopup()
        local popupWidth = math.min(20, managerWidth - 4)
        local popupHeight = #entries + 2
        local popupX = math.max(1, math.min(x, managerWidth - popupWidth - 1))
        menuPopup = program:addFrame({
            x = popupX, y = 4,
            width = popupWidth, height = popupHeight,
            background = theme.window,
            foreground = theme.panelText,
            z = 1000,
        })
        addBevel(menuPopup, 1, 1, popupWidth, popupHeight, theme.highlight, theme.shadow)

        for index, entry in ipairs(entries) do
            local button = menuPopup:addButton({
                x = 2, y = index + 1,
                width = popupWidth - 3, height = 1,
                text = shorten(entry.label, popupWidth - 3),
                background = theme.window,
                foreground = theme.panelText,
            })
            button:onClick(function()
                closePopup()
                entry.action()
            end)
        end
    end

    local menus = {
        { text = "File", width = 6, x = 2, entries = {
            { label = "Run Terminal", action = function() openApp("terminal") end },
            { label = "Close Windows", action = function()
                local opened = manager:list()
                for _, item in ipairs(opened) do manager:close(item.id) end
                status.text = " All application windows closed."
            end },
            { label = "Shutdown", action = function() os.shutdown() end },
        }},
        { text = "Options", width = 9, x = 8, entries = {
            { label = "Arrange Icons", action = function()
                status.text = " Program icons are arranged in Main."
            end },
            { label = "Refresh Groups", action = function()
                status.text = " Restart StormOS to discover new modules."
            end },
        }},
        { text = "Window", width = 8, x = 18, entries = {
            { label = "Minimize All", action = function()
                for _, item in ipairs(manager:list()) do manager:minimize(item.id) end
            end },
            { label = "Restore All", action = function()
                for _, item in ipairs(manager:list()) do manager:restore(item.id) end
            end },
        }},
        { text = "Help", width = 6, x = 27, entries = {
            { label = "About StormOS", action = function() openApp("about") end },
            { label = "Welcome", action = function() openApp("welcome") end },
        }},
    }

    for _, menu in ipairs(menus) do
        if menu.x + menu.width <= managerWidth then
            local button = menuBar:addButton({
                x = menu.x, y = 1,
                width = menu.width, height = 1,
                text = menu.text,
                background = theme.window,
                foreground = theme.panelText,
            })
            button:onClick(function()
                local wasOpen = menuPopup ~= nil
                closePopup()
                if not wasOpen then showPopup(menu.x, menu.entries) end
            end)
        end
    end

    -- Program icons are now a spaced grid, not a long row of adjacent labels.
    local groupWidth = group:getWidth()
    local groupHeight = group:getHeight()
    local tileWidth = math.min(16, math.max(12, groupWidth - 4))
    local tileHeight = 3
    local columnGap, rowGap = 2, 1
    local columns = math.max(1, math.floor((groupWidth - 4) / (tileWidth + columnGap)))
    columns = math.min(columns, 3)
    local maxRows = math.max(1, math.floor((groupHeight - 6) / (tileHeight + rowGap)))

    for index, app in ipairs(apps) do
        local slot = index - 1
        local column = slot % columns
        local row = math.floor(slot / columns)
        if row < maxRows then
            local tileX = 2 + column * (tileWidth + columnGap)
            local tileY = 4 + row * (tileHeight + rowGap)
            -- Raised outer edge with a standard clickable Basalt Button inside.
            addBevel(group, tileX, tileY, tileWidth, tileHeight, theme.highlight, theme.shadow)
            local button = group:addButton({
                x = tileX + 1,
                y = tileY + 1,
                width = tileWidth - 2,
                height = 1,
                text = shorten("[" .. (app.icon or "*") .. "] " .. app.name, tileWidth - 2),
                background = theme.button,
                foreground = theme.buttonText,
            })
            button:onClick(function() openApp(app.id) end)
        end
    end

    if #apps == 0 then
        addLabel(group, 2, 4, groupWidth - 3, "No applications installed.", theme.panelText, theme.window)
    end

    basalt.schedule(function()
        while true do
            sleep(1)
            if status and status.text and status.text:find("programs", 1, true) then
                status.text = " " .. tostring(#apps) .. " programs     " .. os.date("%H:%M")
            end
        end
    end)

    basalt.run()
end

return Desktop
