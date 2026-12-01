return function(ctx)
    local frame = ctx.frame
    local width, height = frame:getWidth(), frame:getHeight()
    local currentPath = "/"
    local rows = {}
    local pathLabel = frame:addLabel({
        x = 2, y = 1, width = width - 3, height = 1,
        text = "Path: /",
        foreground = colors.blue,
    })
    local status = frame:addLabel({
        x = 2, y = height, width = width - 3, height = 1,
        text = "Select a file or directory.",
        foreground = colors.gray,
    })

    local function clearRows()
        for _, row in ipairs(rows) do row:destroy() end
        rows = {}
    end

    local function refresh()
        clearRows()
        pathLabel.text = "Path: " .. currentPath
        local entries = {}
        if fs.exists(currentPath) and fs.isDir(currentPath) then
            entries = fs.list(currentPath)
        end
        table.sort(entries, function(a, b)
            local ap = fs.isDir(fs.combine(currentPath, a))
            local bp = fs.isDir(fs.combine(currentPath, b))
            if ap ~= bp then return ap end
            return a:lower() < b:lower()
        end)

        local maxRows = math.max(1, height - 4)
        if #entries == 0 then
            local label = frame:addLabel({
                x = 2, y = 4, width = width - 3, height = 1,
                text = "(empty directory)",
                foreground = colors.gray,
            })
            table.insert(rows, label)
        end

        for index = 1, math.min(#entries, maxRows) do
            local name = entries[index]
            local fullPath = fs.combine(currentPath, name)
            local isDirectory = fs.isDir(fullPath)
            local prefix = isDirectory and "[DIR] " or "      "
            local button = frame:addButton({
                x = 2,
                y = 3 + index,
                width = width - 3,
                height = 1,
                text = (prefix .. name):sub(1, width - 3),
                background = isDirectory and colors.lightBlue or colors.white,
                foreground = colors.black,
            })
            button:onClick(function()
                if isDirectory then
                    currentPath = fs.combine(currentPath, name)
                    refresh()
                    return
                end

                local size = fs.getSize(fullPath)
                status.text = name .. "  |  " .. tostring(size) .. " bytes"
                local extension = name:match("%.([%w]+)$")
                local textExtensions = {
                    txt = true, lua = true, md = true, json = true,
                    cfg = true, log = true, toml = true,
                }
                if extension and textExtensions[extension:lower()] then
                    local handle = fs.open(fullPath, "r")
                    if handle then
                        local sample = handle.read(120) or ""
                        handle.close()
                        sample = sample:gsub("[%c]", " ")
                        status.text = (name .. ": " .. sample):sub(1, width - 3)
                    end
                end
            end)
            table.insert(rows, button)
        end

        if #entries > maxRows then
            status.text = tostring(#entries) .. " entries; showing first " .. tostring(maxRows)
        end
    end

    local up = frame:addButton({
        x = 2, y = 2, width = 6, height = 1,
        text = "Up",
        background = colors.gray,
        foreground = colors.black,
    })
    up:onClick(function()
        if currentPath ~= "/" then
            currentPath = fs.combine("/", fs.getDir(currentPath))
            if currentPath == "" then currentPath = "/" end
            refresh()
        end
    end)

    local reload = frame:addButton({
        x = 9, y = 2, width = 9, height = 1,
        text = "Refresh",
        background = colors.gray,
        foreground = colors.black,
    })
    reload:onClick(refresh)

    refresh()
end
