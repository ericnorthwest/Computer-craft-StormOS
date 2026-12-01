-- Windows 3.1-inspired Program Manager desktop.
-- Borders are built from ordinary Basalt Frames for older Basalt 2.5 compatibility.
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

local function addBevel(parent, x, y, width, height, highlight, shadow, z)
    if width < 2 or height < 2 then return end
    -- Border strips must remain behind text and controls.
    local level = 1

    parent:addFrame({ x = x, y = y, width = width, height = 1, background = highlight, foreground = highlight, z = level })
    parent:addFrame({ x = x, y = y + 1, width = 1, height = height - 1, background = highlight, foreground = highlight, z = level })
    parent:addFrame({ x = x + 1, y = y + height - 1, width = width - 1, height = 1, background = shadow, foreground = shadow, z = level })
    parent:addFrame({ x = x + width - 1, y = y + 1, width = 1, height = height - 2, background = shadow, foreground = shadow, z = level })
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

    local managerWidth = math.min(72, math.max(22, width - 4))
    local managerHeight = math.min(24, math.max(12, height - 3))
    managerWidth = math.min(managerWidth, width)
    managerHeight = math.min(managerHeight, height)
    local managerX = math.max(1, math.floor((width - managerWidth) / 2) + 1)
    local managerY = math.max(1, math.floor((height - managerHeight) / 2) + 1)

    local program = root:addFrame({
        x = managerX, y = managerY,
        width = managerWidth, height = managerHeight,
        background = theme.window,
        foreground = theme.panelText,
        z = 5,
    })
    addBevel(program, 1, 1, managerWidth, managerHeight, theme.highlight, theme.shadow, 40)

    program:addLabel({
        x = 2, y = 2, width = managerWidth - 3, height = 1,
        text = " Program Manager - StormOS",
        foreground = theme.titleText,
        background = theme.titleActive,
    })

    local menuBar = program:addFrame({
        x = 2, y = 3, width = managerWidth - 2, height = 1,
        background = theme.window,
        foreground = theme.panelText,
        z = 6,
    })

    local group = program:addFrame({
        x = 2, y = 5,
        width = managerWidth - 4,
        height = managerHeight - 7,
        background = theme.window,
        foreground = theme.panelText,
        z = 6,
    })
    addBevel(group, 1, 1, group:getWidth(), group:getHeight(), theme.highlight, theme.shadow, 40)
    addLabel(group, 2, 1, group:getWidth() - 3, "Main", theme.titleText, theme.titleInactive)

    local apps = loader:list()
    local status = addLabel(
        program, 2, managerHeight - 1, managerWidth - 4,
        " " .. tostring(#apps) .. " programs  |  Click an icon to open",
        theme.panelText, theme.window
    )
    local menuPopup = nil

    local function closePopup()
        if menuPopup then
            menuPopup:destroy()
            menuPopup = nil
        end
    end

    local function showPopup(x, entries)
        closePopup()
        local popupWidth = math.min(19, managerWidth - 4)
        local popupHeight = #entries + 2
        local popupX = math.max(1, math.min(x, managerWidth - popupWidth - 1))
        menuPopup = program:addFrame({
            x = popupX, y = 4,
            width = popupWidth, height = popupHeight,
            background = theme.window,
            foreground = theme.panelText,
            z = 1000,
        })
        addBevel(menuPopup, 1, 1, popupWidth, popupHeight, theme.highlight, theme.shadow, 1001)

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
                if entry.action then entry.action() end
            end)
        end
    end

    local function openApp(id)
        closePopup()
        local ok, err = manager:open(id)
        if ok then
            local app = loader:get(id)
            status.text = " " .. ((app and app.name) or id) .. " opened."
        else
            status.text = " Error: " .. tostring(err)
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
                status.text = " Icons are arranged in the Main group."
            end },
            { label = "Refresh Groups", action = function()
                status.text = " Restart StormOS to discover new modules."
            end },
        }},
        { text = "Window", width = 8, x = 17, entries = {
            { label = "Minimize All", action = function()
                for _, item in ipairs(manager:list()) do manager:minimize(item.id) end
            end },
            { label = "Restore All", action = function()
                for _, item in ipairs(manager:list()) do manager:restore(item.id) end
            end },
        }},
        { text = "Help", width = 6, x = 25, entries = {
            { label = "About StormOS", action = function() openApp("about") end },
            { label = "StormOS Help", action = function() openApp("welcome") end },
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

    local groupWidth = group:getWidth()
    local groupHeight = group:getHeight()
    local iconWidth, iconHeight = 10, 2
    local columnGap, rowGap = 1, 0
    local columns = math.max(1, math.floor((groupWidth - 3) / (iconWidth + columnGap)))
    local maxRows = math.max(1, math.floor((groupHeight - 2) / (iconHeight + rowGap)))

    for index, app in ipairs(apps) do
        local slot = index - 1
        local column = slot % columns
        local row = math.floor(slot / columns)
        if row < maxRows then
            local button = group:addButton({
                x = 2 + column * (iconWidth + columnGap),
                y = 3 + row * (iconHeight + rowGap),
                width = iconWidth,
                height = iconHeight,
                text = shorten((app.icon or "*") .. " " .. app.name, iconWidth),
                background = theme.button,
                foreground = theme.buttonText,
            })
            button:onClick(function() openApp(app.id) end)
        end
    end

    if #apps == 0 then
        addLabel(group, 2, 3, groupWidth - 3, "No applications installed.", theme.panelText, theme.window)
    end

    basalt.run()
end

return Desktop
