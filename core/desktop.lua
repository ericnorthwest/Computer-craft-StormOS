-- StormOS desktop built with Basalt widgets and its event router.
-- Modules are loaded by explicit paths so the OS does not need package.path.
local Desktop = {}

local function addText(parent, x, y, width, text, foreground, background)
    return parent:addLabel({
        x = x, y = y, width = width, height = 1,
        text = text, foreground = foreground, background = background,
    })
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

    root:setBackground(theme.desktop)
    root:setForeground(colors.white)

    addText(root, 2, 1, math.max(10, width - 3), "StormOS Desktop", colors.white, theme.desktop)

    local loader = Loader.new(rootPath)
    local manager = WindowManager.new(root, theme, loader, basalt)

    local taskbar = root:addFrame({
        x = 1, y = height, width = width, height = 1,
        background = theme.taskbar, foreground = theme.taskbarText,
        z = 900,
    })

    local startMenu = root:addFrame({
        x = 1,
        y = math.max(2, height - 8),
        width = math.min(20, width),
        height = math.min(8, height - 2),
        background = theme.panel,
        foreground = theme.panelText,
        z = 1000,
        visible = false,
    })

    local startButton = taskbar:addButton({
        x = 1, y = 1, width = 9, height = 1,
        text = "StormOS",
        background = colors.gray,
        foreground = colors.black,
    })

    addText(taskbar, math.max(1, width - 7), 1, 7, os.date("%H:%M"), colors.black, theme.taskbar)

    local taskButtons = {}
    local function refreshTaskbar(items)
        for _, button in ipairs(taskButtons) do
            button:destroy()
        end
        taskButtons = {}

        local x = 10
        local maxX = math.max(10, width - 8)
        for _, item in ipairs(items) do
            if x + 8 > maxX then break end
            local label = item.name
            if #label > 9 then label = label:sub(1, 8) .. "." end
            local button = taskbar:addButton({
                x = x, y = 1, width = 9, height = 1,
                text = label,
                background = item.minimized and colors.gray or colors.white,
                foreground = colors.black,
            })
            button:onClick(function()
                manager:restore(item.id)
            end)
            table.insert(taskButtons, button)
            x = x + 9
        end
    end
    manager:setChangeHandler(refreshTaskbar)

    local apps = loader:list()
    startButton:onClick(function()
        startMenu.visible = not startMenu.visible
    end)

    addText(startMenu, 2, 1, math.max(1, startMenu:getWidth() - 2), "StormOS Programs", colors.white, colors.blue)
    local menuY = 2
    for _, app in ipairs(apps) do
        if menuY < startMenu:getHeight() then
            local button = startMenu:addButton({
                x = 1, y = menuY, width = startMenu:getWidth(), height = 1,
                text = (app.icon or "*") .. " " .. app.name,
                background = theme.panel,
                foreground = theme.panelText,
            })
            button:onClick(function()
                startMenu.visible = false
                local opened, openError = manager:open(app.id)
                if not opened then
                    addText(root, 2, 2, math.max(10, width - 4),
                        "Cannot launch " .. app.name .. ": " .. tostring(openError),
                        colors.red, colors.black)
                end
            end)
            menuY = menuY + 1
        end
    end

    local columns = 1
    local iconY = 3
    for _, app in ipairs(apps) do
        local button = root:addButton({
            x = 2 + (columns - 1) * 17,
            y = iconY,
            width = 15,
            height = 2,
            text = (app.icon or "*") .. " " .. app.name,
            background = colors.lightBlue,
            foreground = colors.black,
        })
        button:onClick(function()
            local opened, openError = manager:open(app.id)
            if not opened then
                button.text = "Error: " .. app.name
                printError(openError)
            end
        end)

        iconY = iconY + 3
        if iconY > math.max(5, height - 5) then
            iconY = 3
            columns = columns + 1
        end
    end

    addText(root, 2, math.max(2, height - 3), math.max(20, width - 4),
        "Click an application icon or open the StormOS menu.", colors.white, theme.desktop)

    if loader:get("welcome") then manager:open("welcome") end
    basalt.run()
end

return Desktop
