<p align="center">
  <a href="https://github.com/reenji/hyprland-dotfiles">
    <img src="https://readme-typing-svg.demolab.com?font=JetBrains+Mono&weight=700&size=40&duration=3500&pause=1200&color=E85D9E&center=true&vCenter=true&width=600&height=80&lines=reenji+dotfiles" alt="reenji dotfiles">
  </a>
</p>

This repository contains all of my personal dotfiles

**English** · [Português](https://github.com/reenji/hyprland-dotfiles/tree/portugues)

My Hyprland setup (0.57, configured in Lua) on Arch Linux. The bar, the
Alt+Tab switcher, the terminal and the sound mixer are frosted glass, and take
their colour from the wallpaper.

![The bar with four different wallpapers](docs/barra.png)

![Alt+Tab](docs/alttab.png)

## Features

- **Bar in three islands** (Waybar): workspaces; open apps in the centre, like a
  dock; tray, network, volume and clock.
- **Alt+Tab** with icons, most recent window first. Includes minimized and
  scratchpad windows.
- **Per-app volume mixer** that drops down from the bar when you click the
  volume: each app's volume with its icon, the sound output, and switches for
  [EasyEffects](https://github.com/wwmm/easyeffects) (equalizer) and
  [SwayOSD](https://github.com/ErikReider/SwayOSD) (volume on screen). Both are on
  by default, with a light equalizer already set (the `Vidro` preset). The full
  mixer (pavucontrol) is on `Super+A`.
- **Wallpaper colours:** the main colour of each new wallpaper tints the glass.
- **Spotify theme** (optional, with [Spicetify](https://spicetify.app)): the same
  glass over the blurred wallpaper. To turn it on, change the wallpaper once, then
  run `spicetify config current_theme Vidro color_scheme Wallpaper` and
  `spicetify backup apply`. After that, new colours show up when Spotify reopens.
- **Minimize windows**, which Hyprland lacks: `Super+Z`, or click in the bar.
- **Scratchpads** for Spotify, Discord and btop.
- **Live wallpapers:** image, GIF or video.
- **PC specs in the terminal** (fastfetch), next to a GIF of your choice.
- App menu, clipboard history, emojis, screen recording, notification center,
  lock screen and logout menu.

## Install

You need Arch Linux (or a derivative) and Hyprland 0.57 or newer, since the
configuration is written in Lua.

```bash
git clone https://github.com/reenji/hyprland-dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh
```

Everything is in English by default. For Brazilian Portuguese, use
`./install.sh --portuguese`: it also switches to the `portugues` branch, where the
code comments are in Portuguese.

The installer updates the system, installs the packages (official ones plus four
from the AUR) and links this folder into `~/.config`, so **keep the folder**.
Existing configuration is moved to `~/.config/backup-dotfiles-<date>`.

If you already have the packages, `./install.sh --links` only links the
configuration.

Then:

1. My wallpapers (`wallpapers/`, about 325 MB) are already copied to
   `~/Pictures/Wallpapers`. Add your own images, GIFs or videos there.
2. Adjust `hypr/modules/monitors.lua`: it is set for a 1920x1080 165 Hz monitor on
   `DP-3`. Other outputs use their preferred mode.
3. Restart the PC and log in to Hyprland. Without the restart, apps with sound may
   close on their own.
4. Pick a wallpaper with `Super+W`.

### Terminal GIF

Put a GIF, video or image in `~/Videos/gif terminal` and run `gif-terminal` with
its name:

```bash
gif-terminal            # lists what is in the folder
gif-terminal cat        # uses cat.gif, cat.mp4, cat.png...
gif-terminal cat 1.3    # the same, 1.3x faster
```

It converts the file (first 20 seconds) and shows up in every new kitty window.
Until you choose one, the Arch logo is shown.

### Undo

Delete the links in `~/.config` (`colors`, `hypr`, `rofi`, `swaync`, `viegphunt`,
`waybar`, `wlogout`, `kitty/kitty.conf`, `fastfetch` and the `app-icons.conf` files
of `pipewire`), the `fastfetch/shell.sh` line in `~/.bashrc`, and move your backup back.

## Shortcuts

`Super+H` shows the full list on screen.

| Shortcut | Action |
|---|---|
| `Super` | App menu |
| `Super+Enter` / `E` / `B` | Terminal / files / browser |
| `Alt+Tab` | Switch windows (`Shift` goes back, `Esc` cancels) |
| `Super+Q` | Close window |
| `Super+Z` / `Super+Shift+Z` | Minimize / restore the last one |
| `Super+Shift+Enter` | Maximize |
| `Super+F11` | Fullscreen |
| `Super+F` | Floating window |
| `Super+arrows` | Move focus (`Shift` swaps, `Ctrl` resizes) |
| `Super+1` to `0` | Go to workspace (`Shift` moves the window) |
| `Super+M` / `D` / `Tab` | Spotify / Discord / btop |
| `Super+W` / `Super+Shift+W` | Choose wallpaper / random |
| `Super+V` / `Super+.` | Clipboard history / emojis |
| `Print` / `Super+Print` | Capture an area / the screen |
| `Super+Shift+R` | Record the screen (toggle) |
| `Super+L` / `Super+Shift+M` | Lock / exit |

`Page Down` toggles the Discord microphone everywhere. If you use that key to
scroll, delete the last line of `hypr/modules/binds.lua`.

## Customize

| To change | Edit |
|---|---|
| Shortcuts | `hypr/modules/binds.lua` |
| Borders, gaps, animations, blur | `hypr/modules/look.lua` |
| Bar style | `waybar/style.css` |
| Bar contents | `waybar/config` |
| PC specs in the terminal | `fastfetch/config-en.jsonc` |
| Power menu | `wlogout/style.css`; size in `viegphunt/power_menu.sh` |
| Lock screen | `hypr/hyprlock.conf`; texts in `viegphunt/lock.sh` |
| Alt+Tab style | `CSS` in `viegphunt/alttab.py` |
| Mixer that drops down from the bar | `viegphunt/volume_panel.py` (style in `CSS`) |
| Full mixer style | `viegphunt/themes/Vidro/gtk-4.0/gtk-dark.css` |
| Equalizer it comes with | `viegphunt/easyeffects/Vidro.json` (first run only; after that, in EasyEffects) |
| On-screen volume style | `viegphunt/osd.css` |
| Terminal glass and colours | `kitty/kitty.conf` |
| Strength of the wallpaper colour | `viegphunt/glass_colors.py` |
| Spotify theme | `viegphunt/spotify_theme.css`; colours in `viegphunt/spotify_theme.py` |

The `kde/` folder is separate: a macOS
look for Plasma that the installer does not apply.

## Credits

Based on [ViegPhunt's dotfiles](https://github.com/ViegPhunt/Dotfiles) (MIT
license, in `licenses/`), converted to Lua. Colours from
[Catppuccin Mocha](https://github.com/catppuccin/catppuccin). The Tux penguin is by
Larry Ewing (lewing@isc.tamu.edu) and The GIMP, vectorized by Simon Budig and
Garrett LeSage (notices in `licenses/Tux.txt`). The wallpapers are not mine: they
belong to their respective artists.
