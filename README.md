# StormOS

A modular CC:Tweaked desktop environment with a clean Windows 3.1 / Program Manager-inspired interface.

## Visual design

- Teal desktop with a centered Program Manager window.
- Classic gray surfaces, navy title bars, and white/gray raised edges.
- Compact File / Options / Window / Help menus.
- Program icons spaced into a 3-column grid rather than a single row.
- App windows use clear title bars, subtle offset shadows, and draggable title regions.
- App window sizes are tuned for readability at monitor text scale 0.5.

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

## Dependencies

StormOS uses Basalt 2.5 from Pyroxenium/Basalt2. It is installed from the official Basalt installer endpoint and remains a separate MIT-licensed dependency. See THIRD_PARTY.md.

The GUI uses terminal cells, not 24-bit pixel rendering. The palette uses term.setPaletteColor where supported and falls back to CC:Tweaked's built-in palette otherwise.
