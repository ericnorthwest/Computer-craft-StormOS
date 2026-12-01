# StormOS

**StormOS** is a modular desktop environment for CC:Tweaked. The interface is built on **Basalt 2.5**, a GUI framework for ComputerCraft with widget rendering, mouse/touch routing, keyboard focus, draggable frames, and an event loop.

This repository is a clean rewrite. The previous repository was empty, so this version establishes a new, testable architecture instead of carrying forward the old hand-written pixel input system.

## What works in this rewrite

- Basalt-powered desktop and clickable application icons.
- Start menu with clickable application entries.
- Real GUI buttons connected through Basalt onClick events.
- Draggable application windows.
- Close and minimize controls.
- Taskbar buttons to restore minimized windows.
- Module discovery from modules/<app-id>/manifest.lua.
- Built-in Terminal, StormPaint color grid, Files browser, Welcome, and About apps.
- Startup splash and automatic boot launcher.
- Runs on the computer terminal or through CC:Tweaked's monitor command.

## Install

On a CC:Tweaked computer with HTTP enabled, run:

\`\`\`text
wget run https://raw.githubusercontent.com/ericnorthwest/Computer-craft-StormOS/main/installer.lua
\`\`\`

The installer asks for a destination (default /StormOS), downloads Basalt 2.5 from the official Basalt installer, downloads the StormOS files, and writes /startup.lua plus the stormos command. An existing /startup.lua is backed up as /startup.lua.stormos-backup.

After installation:

\`\`\`text
reboot
\`\`\`

Or launch manually:

\`\`\`text
stormos
\`\`\`

To run the desktop on an attached monitor:

\`\`\`text
monitor <side> stormos
\`\`\`

Replace <side> with the side or peripheral name accepted by the CC:Tweaked monitor command.

## Requirements

- CC:Tweaked / CraftOS with the HTTP API enabled.
- A color computer or color monitor is recommended.
- Basalt 2.5 is downloaded during installation; the installer needs HTTP access to basalt.madefor.cc and raw.githubusercontent.com.

## Project layout

\`\`\`text
installer.lua
boot.lua
core/
  app_loader.lua
  desktop.lua
  theme.lua
  window_manager.lua
modules/
  welcome/
  terminal/
  paint/
  files/
  about/
docs/
  APP_DEVELOPMENT.md
\`\`\`

## Adding an application

Create a directory under modules/, add manifest.lua and app.lua, then reboot or restart StormOS. See docs/APP_DEVELOPMENT.md.

The manifest returns metadata such as id, name, icon, order, and window dimensions. The app file returns a mount(context) function. Use the supplied Basalt frame to create labels, buttons, inputs, and other widgets. Register actions with button:onClick(function() ... end).

## GUI framework

StormOS uses [Basalt 2.5](https://basalt.madefor.cc/2.5/home.html), maintained in [Pyroxenium/Basalt2](https://github.com/Pyroxenium/Basalt2). Basalt is a separate dependency and is installed using its official installer. Basalt is distributed under the MIT License; see THIRD_PARTY.md.

## Current limitations

- UI is a terminal-cell GUI, not a 24-bit pixel desktop. It is designed to work reliably on CC:Tweaked computers and monitors.
- The built-in Paint is a clickable color-grid prototype, not a full image editor yet.
- Files currently browses local files; the previous CloudFiles HTTP browser is not integrated into this rewrite yet.
- Test on the target Minecraft instance before using this as an unattended startup environment.
