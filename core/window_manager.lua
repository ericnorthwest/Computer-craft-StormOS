-- Compact classic window manager for the StormOS Program Manager.
-- Uses only baseline Basalt frame/button operations (no addBorder extension).
local WindowManager = {}
WindowManager.__index = WindowManager

local function addBevel(parent, x, y, width, height, highlight, shadow, z)
    if width < 2 or height < 2 then return end
    -- Border strips must remain behind text and controls.
    local level = 1
    parent:addFrame({ x = x, y = y, width = width, height = 1, background = highlight, foreground = highlight, z = level })
    parent:addFrame({ x = x, y = y + 1, width = 1, height = height - 1, background = highlight, foreground = highlight, z = level })
    parent:addFrame({ x = x + 1, y = y + height - 1, width = width - 1, height = 1, background = shadow, foreground = shadow, z = level })
    parent:addFrame({ x = x + width - 1, y = y + 1, width = 1, height = height - 2, background = shadow, foreground = shadow, z = level })
end

function WindowManager.new(root, theme, loader, basalt)
    return setmetatable({
        root = root,
        theme = theme,
        loader = loader,
        basalt = basalt,
        windows = {},
        order = {},
        z = 100,
    }, WindowManager)
end

function WindowManager:_applyFocus(activeId)
    for id, item in pairs(self.windows) do
        local color = id == activeId and self.theme.titleActive or self.theme.titleInactive
        if item.titleBar then item.titleBar.background = color end
        if item.titleText then item.titleText.background = color end
    end
end

function WindowManager:list()
    local result = {}
    for _, id in ipairs(self.order) do
        local item = self.windows[id]
        if item then table.insert(result, item) end
    end
    return result
end

function WindowManager:focus(id)
    local item = self.windows[id]
    if not item then return end
    self.z = self.z + 2
    item.shadow.z = self.z - 1
    item.frame.z = self.z
    item.minimized = false
    item.shadow.visible = true
    item.frame.visible = true
    self:_applyFocus(id)
end

function WindowManager:restore(id)
    self:focus(id)
end

function WindowManager:minimize(id)
    local item = self.windows[id]
    if not item then return end
    item.minimized = true
    item.frame.visible = false
    item.shadow.visible = false
end

function WindowManager:close(id)
    local item = self.windows[id]
    if not item then return end
    if item.frame and item.frame.destroy then item.frame:destroy() end
    if item.shadow and item.shadow.destroy then item.shadow:destroy() end
    self.windows[id] = nil

    for index, value in ipairs(self.order) do
        if value == id then
            table.remove(self.order, index)
            break
        end
    end

    local nextId = self.order[#self.order]
    if nextId then self:focus(nextId) end
end

function WindowManager:open(id)
    local existing = self.windows[id]
    if existing then
        self:restore(id)
        return true
    end

    local loaded, loadError = self.loader:load(id)
    if not loaded then return false, loadError end

    local manifest = loaded.manifest
    local requested = manifest.window or {}
    local rootWidth, rootHeight = self.root:getWidth(), self.root:getHeight()
    local width = math.min(requested.width or 32, math.max(18, rootWidth - 4))
    local height = math.min(requested.height or 10, math.max(7, rootHeight - 3))
    width = math.min(width, rootWidth)
    height = math.min(height, rootHeight)

    local offset = (#self.order % 4) * 2
    local x = math.max(1, math.min(rootWidth - width + 1,
        math.floor((rootWidth - width) / 2) + 1 + offset))
    local y = math.max(1, math.min(rootHeight - height + 1,
        math.floor((rootHeight - height) / 2) + 1 + offset))

    self.z = self.z + 2
    local shadow = self.root:addFrame({
        x = math.min(rootWidth - width + 1, x + 1),
        y = math.min(rootHeight - height + 1, y + 1),
        width = width, height = height,
        background = self.theme.shadow,
        foreground = self.theme.shadow,
        z = self.z - 1,
    })

    local win = self.root:addFrame({
        x = x, y = y,
        width = width, height = height,
        z = self.z,
        background = self.theme.window,
        foreground = self.theme.panelText,
        draggable = true,
        draggingMap = {
            { x = 1, y = 1, width = math.max(1, width - 5), height = 1 },
        },
    })
    addBevel(win, 1, 1, width, height, self.theme.highlight, self.theme.shadow, self.z + 10)

    local titleBar = win:addFrame({
        x = 2, y = 2,
        width = width - 2, height = 1,
        background = self.theme.titleActive,
        foreground = self.theme.titleText,
    })

    local titleText = titleBar:addLabel({
        x = 1, y = 1,
        width = math.max(1, width - 10), height = 1,
        text = manifest.name,
        foreground = self.theme.titleText,
        background = self.theme.titleActive,
    })

    local minimize = titleBar:addButton({
        x = width - 8, y = 1, width = 2, height = 1,
        text = "_",
        foreground = self.theme.buttonText,
        background = self.theme.button,
    })

    local close = titleBar:addButton({
        x = width - 5, y = 1, width = 2, height = 1,
        text = "X",
        foreground = self.theme.buttonText,
        background = self.theme.button,
    })

    local content = win:addFrame({
        x = 2, y = 3,
        width = math.max(1, width - 2),
        height = math.max(1, height - 3),
        background = self.theme.window,
        foreground = self.theme.panelText,
    })

    local item = {
        id = id,
        name = manifest.name,
        frame = win,
        shadow = shadow,
        titleBar = titleBar,
        titleText = titleText,
        content = content,
        minimized = false,
    }
    self.windows[id] = item
    table.insert(self.order, id)

    minimize:onClick(function() self:minimize(id) end)
    close:onClick(function() self:close(id) end)
    win:onFocus(function()
        if self.windows[id] then self:focus(id) end
    end)

    local context = {
        basalt = self.basalt,
        root = self.root,
        frame = content,
        window = win,
        manifest = manifest,
        openApp = function(appId) return self:open(appId) end,
        closeApp = function(appId) return self:close(appId) end,
        system = {
            openApp = function(appId) return self:open(appId) end,
            reboot = os.reboot,
            shutdown = os.shutdown,
        },
    }

    local ok, mountError = pcall(loaded.module.mount, context)
    if not ok then
        content:addLabel({
            x = 2, y = 2,
            width = math.max(1, width - 6),
            height = 4,
            text = "Application error:\n" .. tostring(mountError),
            foreground = self.theme.error,
        })
    end

    self:_applyFocus(id)
    return true
end

return WindowManager
