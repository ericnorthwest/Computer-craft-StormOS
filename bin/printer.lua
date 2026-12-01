-- StormOS printer command.
-- Usage: printer <path-to-file>

local args = { ... }

local function fail(message)
    error(message, 0)
end

if #args ~= 1 then
    print("Usage: printer <path-to-file>")
    print("Supports text files and PNG images.")
    return
end

local path = shell.resolve(args[1])
if not path or not fs.exists(path) or fs.isDir(path) then
    fail("File not found: " .. tostring(args[1]))
end

local extension = path:match("%.([^%.]+)$")
extension = extension and extension:lower() or ""

if extension ~= "png" and extension ~= "txt" and extension ~= "log"
    and extension ~= "md" and extension ~= "lua" and extension ~= "cfg"
    and extension ~= "json" and extension ~= "csv" then
    print("Unknown extension. Printing as plain text.")
end

local function hasPrinter(name)
    if peripheral.hasType then
        local ok, result = pcall(peripheral.hasType, name, "printer")
        if ok then return result end
    end

    local ok, a, b, c = pcall(peripheral.getType, name)
    if not ok then return false end

    local function matches(value)
        if value == "printer" then return true end
        if type(value) == "table" then
            for _, item in pairs(value) do
                if item == "printer" then return true end
            end
        end
        return false
    end

    return matches(a) or matches(b) or matches(c)
end

local printers = {}
for _, name in ipairs(peripheral.getNames()) do
    if hasPrinter(name) then
        printers[#printers + 1] = name
    end
end
table.sort(printers)

if #printers == 0 then
    fail("No printer peripheral found. Connect a CC:Tweaked printer.")
end

local selectedName
if #printers == 1 then
    selectedName = printers[1]
    print("Printer detected: " .. selectedName)
else
    print("Several printers were detected:")
    for index, name in ipairs(printers) do
        local wrapped = peripheral.wrap(name)
        local ink = wrapped and wrapped.getInkLevel and wrapped.getInkLevel() or "?"
        local paper = wrapped and wrapped.getPaperLevel and wrapped.getPaperLevel() or "?"
        print(string.format("  %d) %s  (ink: %s, paper: %s)", index, name, tostring(ink), tostring(paper)))
    end
    write("Select printer number (q to cancel): ")
    local choice = read()
    if choice:lower() == "q" then return end
    local index = tonumber(choice)
    if not index or index < 1 or index > #printers or index % 1 ~= 0 then
        fail("Invalid printer selection.")
    end
    selectedName = printers[index]
end

local printer = peripheral.wrap(selectedName)
if not printer then fail("Could not connect to printer: " .. selectedName) end

local fileName = fs.getName(path)
local pageCount = 0
local pageWidth, pageHeight
local pageOpen = false

local function startPage(title)
    local ok, result = pcall(printer.newPage)
    if not ok then fail("Could not start a page: " .. tostring(result)) end
    if not result then
        fail("The printer could not start a page. Check paper and ink.")
    end

    pageOpen = true
    pageCount = pageCount + 1
    pageWidth, pageHeight = printer.getPageSize()
    if not pageWidth or not pageHeight or pageWidth < 1 or pageHeight < 1 then
        fail("The printer returned an invalid page size.")
    end

    if printer.setPageTitle then
        pcall(printer.setPageTitle, title or fileName)
    end
end

local function finishPage()
    if not pageOpen then return end
    local ok, result = pcall(printer.endPage)
    pageOpen = false
    if not ok then fail("Could not finish the page: " .. tostring(result)) end
    if not result then
        fail("The printer could not finish the page. Check the output tray, paper and ink.")
    end
end

local function utf8Chunks(text, limit)
    local chunks, current, count = {}, {}, 0
    local position = 1

    while position <= #text do
        local first = text:byte(position)
        local length = 1
        if first >= 240 then
            length = 4
        elseif first >= 224 then
            length = 3
        elseif first >= 192 then
            length = 2
        end

        local character = text:sub(position, position + length - 1)
        position = position + length

        if count >= limit then
            chunks[#chunks + 1] = table.concat(current)
            current = {}
            count = 0
        end

        current[#current + 1] = character
        count = count + 1
    end

    if #current > 0 or #chunks == 0 then
        chunks[#chunks + 1] = table.concat(current)
    end

    return chunks
end

local function printTextFile()
    local file, err = fs.open(path, "r")
    if not file then fail("Cannot open file: " .. tostring(err)) end

    startPage(fileName)
    local row = 0
    local foundLine = false

    local function writeLine(line)
        foundLine = true
        line = line:gsub("\r", ""):gsub("\t", "    ")
        local chunks = utf8Chunks(line, pageWidth)

        for _, chunk in ipairs(chunks) do
            if row >= pageHeight then
                finishPage()
                startPage(fileName .. " - continued")
                row = 0
            end

            if #chunk > 0 then
                printer.setCursorPos(1, row + 1)
                printer.write(chunk)
            end
            row = row + 1
        end
    end

    while true do
        local line = file.readLine()
        if line == nil then break end
        writeLine(line)
    end
    file.close()

    if not foundLine then writeLine("") end
    finishPage()
end

local function component(pixel, maximum)
    if pixel == nil then return 0 end
    return pixel / maximum
end

local function pixelColour(pixel, image)
    local maximum = 2 ^ image.bit_depth - 1
    local red, green, blue, alpha = 1, 1, 1, 1

    if image.color_type == 0 then
        local value = component(pixel.v, maximum)
        red, green, blue = value, value, value
    elseif image.color_type == 2 then
        red = component(pixel.r, maximum)
        green = component(pixel.g, maximum)
        blue = component(pixel.b, maximum)
    elseif image.color_type == 3 then
        local entry = image.palette and image.palette[pixel.v]
        if not entry then fail("PNG palette entry is missing.") end
        red = component(entry.r, 255)
        green = component(entry.g, 255)
        blue = component(entry.b, 255)
    elseif image.color_type == 4 then
        local value = component(pixel.v, maximum)
        red, green, blue = value, value, value
        alpha = component(pixel.a, maximum)
    elseif image.color_type == 6 then
        red = component(pixel.r, maximum)
        green = component(pixel.g, maximum)
        blue = component(pixel.b, maximum)
        alpha = component(pixel.a, maximum)
    else
        fail("This PNG colour format is not supported.")
    end

    -- Transparent pixels are blended against the printer's white paper.
    red = red * alpha + (1 - alpha)
    green = green * alpha + (1 - alpha)
    blue = blue * alpha + (1 - alpha)

    return 0.2126 * red + 0.7152 * green + 0.0722 * blue
end

local function printPngFile()
    local fileSize = fs.getSize(path)
    if fileSize > 2 * 1024 * 1024 then
        fail("PNG file is larger than 2 MiB. Resize it before printing.")
    end

    local file, err = fs.open(path, "rb")
    if not file then fail("Cannot open PNG file: " .. tostring(err)) end
    local raw = file.readAll()
    file.close()

    local pngPath = "/StormOS/lib/png.lua"
    if not fs.exists(pngPath) then fail("StormOS PNG decoder is missing.") end

    local png = dofile(pngPath)
    local ok, image = pcall(png.load, raw)
    if not ok then fail("Could not decode PNG: " .. tostring(image)) end
    if not image or not image.data or not image.width or not image.height then
        fail("Invalid or unsupported PNG image.")
    end

    if image.width < 1 or image.height < 1 or image.width * image.height > 262144 then
        fail("PNG dimensions are too large. Maximum pixel count is 262144.")
    end

    local okPixels, iterator = pcall(png.pixels, image)
    if not okPixels then fail("Could not read PNG pixels: " .. tostring(iterator)) end

    startPage(fileName)
    local scale = math.min(1, pageWidth / image.width, pageHeight / image.height)
    local outputWidth = math.max(1, math.floor(image.width * scale))
    local outputHeight = math.max(1, math.floor(image.height * scale))

    local sums, counts = {}, {}
    for y = 1, outputHeight do
        sums[y] = {}
        counts[y] = {}
    end

    for pixel, x, y in iterator do
        local targetX = math.min(outputWidth, math.floor(x * outputWidth / image.width) + 1)
        local targetY = math.min(outputHeight, math.floor(y * outputHeight / image.height) + 1)
        sums[targetY][targetX] = (sums[targetY][targetX] or 0) + pixelColour(pixel, image)
        counts[targetY][targetX] = (counts[targetY][targetX] or 0) + 1
    end

    local shades = { "@", "%", "#", "*", "+", "=", "-", ":", ".", " " }
    local left = math.floor((pageWidth - outputWidth) / 2)
    local top = math.floor((pageHeight - outputHeight) / 2)

    for y = 1, outputHeight do
        local line = {}
        for x = 1, outputWidth do
            local count = counts[y][x] or 1
            local luminance = (sums[y][x] or 1) / count
            local shade = math.floor(luminance * (#shades - 1) + 1.5)
            shade = math.max(1, math.min(#shades, shade))
            line[#line + 1] = shades[shade]
        end

        printer.setCursorPos(left + 1, top + y)
        printer.write(table.concat(line))
    end

    finishPage()
end

local ok, err = pcall(function()
    if extension == "png" then
        printPngFile()
    else
        printTextFile()
    end
end)

if not ok then
    if pageOpen then pcall(printer.endPage) end
    printError(tostring(err))
    return
end

print(string.format("Printed %s on %s (%d page%s).", fileName, selectedName, pageCount, pageCount == 1 and "" or "s"))
if printer.getInkLevel and printer.getPaperLevel then
    print("Ink: " .. tostring(printer.getInkLevel()) .. " | Paper: " .. tostring(printer.getPaperLevel()))
end
