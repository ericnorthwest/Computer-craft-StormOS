-- Discovers modular applications from modules/<id>/manifest.lua and app.lua.
local Loader = {}
Loader.__index = Loader

function Loader.new(root)
    return setmetatable({
        root = root,
        modulesPath = fs.combine(root, "modules"),
        cache = {},
    }, Loader)
end

function Loader:list()
    local result = {}
    if not fs.exists(self.modulesPath) then return result end

    for _, folder in ipairs(fs.list(self.modulesPath)) do
        local directory = fs.combine(self.modulesPath, folder)
        local manifestPath = fs.combine(directory, "manifest.lua")
        if fs.isDir(directory) and fs.exists(manifestPath) then
            local chunk = loadfile(manifestPath)
            if chunk then
                local ok, manifest = pcall(chunk)
                if ok and type(manifest) == "table" and
                    type(manifest.id) == "string" and
                    type(manifest.name) == "string" and
                    manifest.enabled ~= false then
                    manifest.directory = directory
                    manifest.folder = folder
                    table.insert(result, manifest)
                end
            end
        end
    end

    table.sort(result, function(a, b)
        return (a.order or 100) < (b.order or 100)
    end)
    return result
end

function Loader:get(id)
    for _, manifest in ipairs(self:list()) do
        if manifest.id == id then return manifest end
    end
    return nil
end

function Loader:load(id)
    local manifest = self:get(id)
    if not manifest then return nil, "Application not found: " .. tostring(id) end

    local appPath = fs.combine(manifest.directory, "app.lua")
    if not fs.exists(appPath) then return nil, "Missing app.lua: " .. appPath end

    local chunk, loadError = loadfile(appPath)
    if not chunk then return nil, loadError end

    local ok, app = pcall(chunk)
    if not ok then return nil, app end

    if type(app) == "function" then
        app = { mount = app }
    end
    if type(app) ~= "table" or type(app.mount) ~= "function" then
        return nil, "app.lua must return a function or a table with mount(context)."
    end

    return {
        manifest = manifest,
        module = app,
    }
end

return Loader
