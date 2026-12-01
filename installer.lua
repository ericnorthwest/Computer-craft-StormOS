-- StormOS minimal installer for CC:Tweaked.
-- Run: wget run https://raw.githubusercontent.com/ericnorthwest/Computer-craft-StormOS/main/installer.lua

local REPO = "https://raw.githubusercontent.com/ericnorthwest/Computer-craft-StormOS/main/"
local TARGET = "/StormOS"
local STAGE = "/StormOS.installing"

local FILES = {
    "boot.lua",
    "startup.lua",
    "bin/printer.lua",
    "lib/png.lua",
}

local function writeLine(text, colour)
    if colour and term.isColor() then term.setTextColor(colour) end
    print(text)
    if colour and term.isColor() then term.setTextColor(colors.white) end
end

local function writeFile(path, content)
    local directory = fs.getDir(path)
    if directory ~= "" then fs.makeDir(directory) end

    local file, err = fs.open(path, "w")
    if not file then error("Cannot write " .. path .. ": " .. tostring(err), 0) end
    file.write(content)
    file.close()
end

local function stamp()
    if os.epoch then
        local ok, value = pcall(os.epoch, "utc")
        if ok and value then return tostring(value) end
    end
    return tostring(math.floor(os.clock() * 1000))
end

local function download(relative)
    local response, err = http.get(REPO .. relative)
    if not response then
        error("Download failed for " .. relative .. ": " .. tostring(err), 0)
    end

    local body = response.readAll()
    response.close()

    if type(body) ~= "string" or #body == 0 then
        error("The downloaded file is empty: " .. relative, 0)
    end

    return body
end

local function progress(done, total, label)
    local width = 24
    local ratio = done / total
    local filled = math.floor(width * ratio)
    local bar = string.rep("#", filled) .. string.rep("-", width - filled)

    term.setCursorPos(1, select(2, term.getCursorPos()))
    term.clearLine()
    write(string.format("[%s] %3d%%  %s", bar, math.floor(ratio * 100), label))
end

local function run()
    if not http then
        error("HTTP is disabled. Enable it in the CC:Tweaked server configuration.", 0)
    end

    term.setCursorBlink(false)
    term.setBackgroundColor(colors.black)
    term.setTextColor(colors.white)
    term.clear()

    print("================================")
    print("          STORMOS SETUP")
    print("================================")
    print("")
    print("This will install StormOS to " .. TARGET .. ".")
    print("Your existing startup.lua and StormOS folder")
    print("will be backed up before replacement.")
    print("")

    if fs.exists(TARGET) then
        write("An existing StormOS folder was found. Replace it? [y/N]: ")
        local answer = read()
        if answer:lower() ~= "y" then
            print("Installation cancelled.")
            return
        end
    end

    print("")
    print("Downloading system files...")
    if fs.exists(STAGE) then fs.delete(STAGE) end
    fs.makeDir(STAGE)

    local ok, err = pcall(function()
        for index, relative in ipairs(FILES) do
            local body = download(relative)
            writeFile(fs.combine(STAGE, relative), body)
            progress(index, #FILES, relative)
        end
    end)

    if not ok then
        if fs.exists(STAGE) then fs.delete(STAGE) end
        error(err, 0)
    end

    print("")
    print("")
    print("Installing...")

    local backup = nil
    local startupBackup = nil

    local installOK, installErr = pcall(function()
        if fs.exists(TARGET) then
            backup = TARGET .. ".backup-" .. stamp()
            fs.move(TARGET, backup)
        end

        fs.move(STAGE, TARGET)

        if fs.exists("/startup.lua") then
            local oldFile = fs.open("/startup.lua", "r")
            local oldText = oldFile and oldFile.read(256) or ""
            if oldFile then oldFile.close() end

            local isStormOS = oldText and oldText:find("STORMOS_ROOT", 1, true)
            if not isStormOS then
                startupBackup = "/startup.lua.stormos-backup"
                if fs.exists(startupBackup) then
                    startupBackup = startupBackup .. "-" .. stamp()
                end
                fs.copy("/startup.lua", startupBackup)
            end
        end

        -- Ensure CraftOS actually runs the user startup hook on every boot.
        if settings and settings.set then
            settings.set("shell.allow_startup", true)
            settings.save()
        end

        fs.copy(TARGET .. "/startup.lua", "/startup.lua")
    end)

    if not installOK then
        if fs.exists(STAGE) then fs.delete(STAGE) end
        if fs.exists(TARGET) then fs.delete(TARGET) end
        if backup and fs.exists(backup) then fs.move(backup, TARGET) end
        error("Installation failed: " .. tostring(installErr), 0)
    end

    term.setBackgroundColor(colors.black)
    term.setTextColor(colors.lime)
    term.clear()
    term.setCursorPos(2, 3)
    print("StormOS installed successfully.")
    term.setTextColor(colors.white)
    print("")
    print("Location: " .. TARGET)
    print("Startup:  /startup.lua")
    if backup then print("Old files: " .. backup) end
    if startupBackup then print("Old startup: " .. startupBackup) end
    print("")
    print("Restart the computer to start StormOS:")
    print("  reboot")
end

local ok, err = pcall(run)
if not ok then
    term.setBackgroundColor(colors.black)
    term.setTextColor(colors.red)
    print("")
    print("StormOS installer error:")
    term.setTextColor(colors.white)
    print(tostring(err))
end
