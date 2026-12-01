# StormOS

A minimal, shell-first system layer for CC:Tweaked. StormOS does not replace the CraftOS BIOS: it adds a branded startup sequence and a small set of commands.

## Requirements

- CC:Tweaked 1.117.0 or newer.
- Minecraft 1.21.1.
- CC: Graphics is recommended for the pixel boot screen. Without it, StormOS uses a text-mode fallback.
- HTTP must be enabled in the CC:Tweaked server configuration during installation.
- A CC:Tweaked printer with paper and ink for the printer command.

## Install

Run this in the computer:

    wget run https://raw.githubusercontent.com/ericnorthwest/Computer-craft-StormOS/main/installer.lua

Then restart:

    reboot

The installer downloads the system into /StormOS and installs /startup.lua. Existing files are backed up before they are replaced:

- Existing /StormOS becomes /StormOS.backup-<timestamp>.
- Existing /startup.lua is copied to /startup.lua.stormos-backup (or a timestamped variant).

The installer stages all downloads before replacing the active installation, so a failed download does not leave a half-installed system.

## Startup

Every boot shows a five-second StormOS splash inspired by classic Windows-era boot screens. When CC: Graphics is available, the splash is rendered in pixel mode. The normal CraftOS shell appears afterwards.

StormOS changes the version string displayed by the shell from CraftOS to StormOS 1.0 by overriding os.version() in the user startup script. The underlying CC:Tweaked BIOS and CraftOS APIs remain intact.

## Printer

The printer program is available as a shell command:

    printer <path-to-file>

Examples:

    printer /home/report.txt
    printer /home/picture.png
    printer "/home/my report.txt"

- Printers are detected automatically.
- If multiple printers are connected, StormOS asks which one to use.
- Text files are wrapped and split across pages.
- PNG images are resized to fit a printer page and converted into monochrome character shading. The printer peripheral accepts text, not native PNG pixels, so PNG output is an approximation rather than a full-colour print.
- The PNG reader supports non-interlaced grayscale, RGB, indexed-colour, grayscale-alpha and RGBA images with 8-bit or 16-bit channels. Some PNG compression variants may not be supported by the bundled decoder.

## Project layout

    installer.lua
    startup.lua
    boot.lua
    bin/printer.lua
    lib/png.lua
    README.md
    THIRD_PARTY.md
