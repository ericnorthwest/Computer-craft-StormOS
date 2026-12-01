# Writing StormOS applications

StormOS discovers application folders under:

\`\`\`text
/StormOS/modules/<app-id>/
  manifest.lua
  app.lua
\`\`\`

The application folder name is not required to match the ID, but keeping them the same is recommended.

## 1. manifest.lua

A manifest returns a Lua table:

\`\`\`lua
return {
    id = "clock",
    name = "Clock",
    icon = "C",
    description = "A simple clock application.",
    order = 20,
    enabled = true,
    window = {
        width = 32,
        height = 10,
    },
}
\`\`\`

- id: unique application identifier.
- name: display name shown on the desktop and Start menu.
- icon: one-character icon/text prefix.
- description: short description.
- order: lower numbers appear first.
- enabled: set to false to hide the application.
- window.width / window.height: preferred window size.

## 2. app.lua

An application returns a function. StormOS calls it after creating the window:

\`\`\`lua
return function(ctx)
    local frame = ctx.frame

    local status = frame:addLabel({
        x = 2,
        y = 2,
        width = 24,
        height = 1,
        text = "Waiting for a click",
        foreground = colors.black,
    })

    local button = frame:addButton({
        x = 2,
        y = 4,
        width = 18,
        height = 2,
        text = "Click me",
        background = colors.blue,
        foreground = colors.white,
    })

    button:onClick(function()
        status.text = "Button works!"
    end)
end
\`\`\`

## Context object

ctx contains:

- ctx.frame: Basalt frame reserved for application content.
- ctx.window: outer window frame.
- ctx.root: desktop root frame.
- ctx.basalt: loaded Basalt library.
- ctx.manifest: this application's manifest.
- ctx.openApp(id): open another application.
- ctx.closeApp(id): close an application.
- ctx.system.openApp(id): same as ctx.openApp.
- ctx.system.reboot() and ctx.system.shutdown(): system power functions.

## Important GUI rules

1. Build widgets on ctx.frame, not directly on the terminal.
2. Connect every action with a Basalt event such as onClick(...) or onEnter(...).
3. Do not start a second basalt.run() loop from an application. StormOS owns the main event loop.
4. Keep file operations protected with pcall where a user-selected path is involved.
5. Give every button enough width for its label, especially on physical monitors.
6. Avoid blocking sleep() loops in event handlers; use Basalt scheduling or timers for periodic work.

## Example app that opens another app

\`\`\`lua
return function(ctx)
    local button = ctx.frame:addButton({
        x = 2, y = 2, width = 20, height = 2,
        text = "Open Terminal",
    })

    button:onClick(function()
        local ok, err = ctx.openApp("terminal")
        if not ok then
            print(err)
        end
    end)
end
\`\`\`
