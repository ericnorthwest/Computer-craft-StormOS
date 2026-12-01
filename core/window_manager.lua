-- Basalt-backed window manager.
local WindowManager = {}
WindowManager.__index = WindowManager

function WindowManager.new(root, theme, loader, basalt)
    return setmetatable({
        root = root,
        theme = theme,
        loader = loader,
        basalt = basalt,
        windows = {},
        order = {},
        z = 20,
        onChange = nil,
    }, WindowManager)
end

function WindowManager:setChangeHandler(callback)
    self.onChange = callback
end

function WindowManager:_changed()
    if self.onChange then
        pcall(self.onChange, self:list())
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
    self.z = self.z + 1
    item.frame.z = self.z
    item.minimized = false
    item.frame.visible = true
    self:_changed()
end

function WindowManager:restore(id)
    self:focus(id)
end

function WindowManager:minimize(id)
    local item = self.windows[id]
    if not item then return end
    item.minimized = true
    item.frame.visible = false
    self:_changed()
end

function WindowManager:close(id)
    local item = self.windows[id]
    if not item then return end

    if item.frame and item.frame.destroy then
        item.frame:destroy()
    end
    self.windows[id] = nil

    for index, value in ipairs(self.order) do
        if value == id then
            table.remove(self.order, index)
            break
        end
    end

    self:_changed()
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
    local width = math.min(requested.width or 38, math.max(20, rootWidth - 2))
    local height = math.min(requested.height or 13, math.max(8, rootHeight - 2))
    local x = math.max(1, math.floor((rootWidth - width) / 2) + 1)
    local y = math.max(1, math.floor((rootHeight - height) / 2) + 1)

    self.z = self.z + 1
    local win = self.root:addFrame({
        x = x,
        y = y,
        width = width,
        height = height,
        z = self.z,
        background = self.theme.window,
        foreground = self.theme.panelText,
        draggable = true,
        draggingMap = {
            { x = 1, y = 1, width = math.max(1, width - 3), height = 1 },
        },
    })

    win:addLabel({
        x = 2,
        y = 1,
        width = math.max(1, width - 4),
        height = 1,
        text = " " .. manifest.name,
        foreground = self.theme.titleText,
        background = self.theme.titleActive,
    })

    local minimize = win:addButton({
        x = width - 2,
        y = 1,
        width = 1,
        height = 1,
        text = "_",
        foreground = self.theme.titleText,
        background = self.theme.titleActive,
    })

    local close = win:addButton({
        x = width - 1,
        y = 1,
        width = 2,
        height = 1,
        text = "X",
        foreground = self.theme.titleText,
        background = colors.red,
    })

    local content = win:addFrame({
        x = 2,
        y = 2,
        width = math.max(1, width - 2),
        height = math.max(1, height - 2),
        background = self.theme.panel,
        foreground = self.theme.panelText,
    })

    local item = {
        id = id,
        name = manifest.name,
        frame = win,
        content = content,
        minimized = false,
    }
    self.windows[id] = item
    table.insert(self.order, id)

    minimize:onClick(function()
        self:minimize(id)
    end)
    close:onClick(function()
        self:close(id)
    end)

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
            x = 2,
            y = 2,
            width = math.max(1, width - 6),
            height = 4,
            text = "Application error:\n" .. tostring(mountError),
            foreground = colors.red,
        })
    end

    self:_changed()
    return true
end

return WindowManager
