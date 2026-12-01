return function(ctx)
    local frame = ctx.frame
    local width, height = frame:getWidth(), frame:getHeight()
    local maxLines = math.max(3, height - 3)
    local output = {}
    local lineElements = {}

    local function push(text, color)
        table.insert(output, {
            text = tostring(text or ""),
            color = color or colors.black,
        })
        while #output > maxLines do
            table.remove(output, 1)
        end

        for _, element in ipairs(lineElements) do
            element:destroy()
        end
        lineElements = {}

        for index, entry in ipairs(output) do
            local label = frame:addLabel({
                x = 2,
                y = index + 1,
                width = width - 3,
                height = 1,
                text = entry.text:sub(1, width - 3),
                foreground = entry.color,
            })
            table.insert(lineElements, label)
        end
    end

    frame:addLabel({
        x = 2, y = 1, width = width - 3, height = 1,
        text = "Storm Terminal  |  type help",
        foreground = colors.blue,
    })

    local function execute(raw)
        local command = raw:match("^%s*(.-)%s*$")
        if command == "" then return end

        push(">" .. command, colors.blue)
        local name, argument = command:match("^(%S+)%s*(.-)$")
        name = (name or ""):lower()

        if name == "help" then
            push("help, clear, date, ls [path], pwd, open <app>, about")
        elseif name == "clear" then
            output = {}
            for _, element in ipairs(lineElements) do element:destroy() end
            lineElements = {}
        elseif name == "date" then
            push(os.date("%Y-%m-%d %H:%M:%S"))
        elseif name == "pwd" then
            push("/")
        elseif name == "ls" then
            local path = argument ~= "" and fs.combine("/", argument) or "/"
            if not fs.exists(path) or not fs.isDir(path) then
                push("Not a directory: " .. path, colors.red)
            else
                local entries = fs.list(path)
                if #entries == 0 then push("(empty)") end
                for _, entry in ipairs(entries) do
                    local full = fs.combine(path, entry)
                    push((fs.isDir(full) and "[DIR] " or "      ") .. entry)
                end
            end
        elseif name == "open" then
            if argument == "" then
                push("Usage: open terminal|paint|files|about", colors.yellow)
            else
                local ok, err = ctx.openApp(argument:lower())
                push(ok and ("Opened " .. argument) or tostring(err), ok and colors.green or colors.red)
            end
        elseif name == "about" then
            push("StormOS modular desktop")
            push("GUI engine: Basalt 2.5")
        elseif name == "echo" then
            push(argument)
        elseif name == "reboot" then
            os.reboot()
        elseif name == "shutdown" then
            os.shutdown()
        else
            push("Unknown command: " .. name, colors.red)
        end
    end

    local input = frame:addInput({
        x = 2,
        y = height,
        width = width - 3,
        height = 1,
        placeholder = "Enter command...",
        background = colors.white,
        foreground = colors.black,
    })

    input:onEnter(function(self, text)
        self.text = ""
        execute(text)
    end)

    push("StormOS terminal ready.", colors.green)
    input:focus()
end
