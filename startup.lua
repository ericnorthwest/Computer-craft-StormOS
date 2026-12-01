-- StormOS startup hook.
-- This runs before the CraftOS shell displays its version banner.

_G.STORMOS_ROOT = "/StormOS"

-- The CraftOS shell prints os.version() as its header.
-- Override only the displayed version; the CC:Tweaked BIOS remains untouched.
os.version = function()
    return "StormOS 1.0"
end

if shell and shell.path and shell.setPath then
    local binPath = STORMOS_ROOT .. "/bin"
    local currentPath = shell.path()
    if not currentPath:find(binPath, 1, true) then
        shell.setPath(currentPath .. ":" .. binPath)
    end
end

local bootPath = fs.combine(STORMOS_ROOT, "boot.lua")
local ok, err = pcall(dofile, bootPath)

if not ok then
    pcall(function()
        if term.setGraphicsMode then term.setGraphicsMode(false) end
    end)

    term.setBackgroundColor(colors.black)
    term.setTextColor(colors.red)
    term.clear()
    term.setCursorPos(2, 2)
    print("StormOS startup error")
    term.setTextColor(colors.white)
    print(tostring(err))
    print("")
    print("The CraftOS shell will continue.")
    sleep(2)
end
