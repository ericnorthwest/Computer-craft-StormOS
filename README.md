# StormOS

A modular CC:Tweaked desktop environment with a classic Windows 3.1 / Program Manager-inspired interface.

## Current design

- Teal desktop palette and classic gray panels.
- Navy title bars and compact framed windows.
- Program Manager with File, Options, Window, and Help menus.
- Small application icons arranged in the Main program group.
- Compact windows with minimize, close, and drag controls.
- Basalt 2.5 handles widgets, focus, clicks, and monitor touch events.
- On monitors that support it, StormOS selects text scale 0.5 for a denser desktop.

## Install

On a CC:Tweaked computer with HTTP enabled:

\`\`\`text
wget run https://raw.githubusercontent.com/ericnorthwest/Computer-craft-StormOS/main/installer.lua
\`\`\`

Choose the install directory (default /StormOS), then reboot.

\`\`\`text
reboot
\`\`\`

To run on an attached monitor:

\`\`\`text
monitor <side> stormos
\`\`\`

## Applications

Terminal, StormPaint, Files, Welcome, and About are discovered from modules/<id>/manifest.lua and modules/<id>/app.lua.

See docs/APP_DEVELOPMENT.md for the application API.

## Dependencies

StormOS uses Basalt 2.5 from Pyroxenium/Basalt2. It is installed from the official Basalt installer endpoint and remains a separate MIT-licensed dependency. See THIRD_PARTY.md.

The GUI uses terminal cells, not 24-bit pixel rendering. The palette uses term.setPaletteColor where supported and falls back to CC:Tweaked's built-in palette otherwise.
