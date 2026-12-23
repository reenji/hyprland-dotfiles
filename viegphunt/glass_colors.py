#!/usr/bin/env python3
"""Tints the glass of the bar, notifications, Alt+Tab, the terminal and the focus border with the wallpaper's main colour.
Usage: glass_colors.py <wallpaper> | --show <wallpaper>... (only prints colours)"""
import colorsys
import os
import subprocess
import sys

CHOSEN = os.path.expanduser("~/.cache/glass.css")  # imported after colors.css
BINS = 24


def pixels(path):
    """Thumbnail of the wallpaper; for video, its first keyframes."""
    raw = subprocess.run(
        ["ffmpeg", "-v", "error", "-skip_frame", "nokey", "-t", "10", "-i", path,
         "-vf", "scale=64:36:flags=area,format=rgb24", "-fps_mode", "passthrough",
         "-frames:v", "5", "-f", "rawvideo", "-"],
        stdin=subprocess.DEVNULL, capture_output=True, check=True).stdout
    return [colorsys.rgb_to_hsv(*(c / 255 for c in raw[i:i + 3]))
            for i in range(0, len(raw) - 2, 3)]


def main_color(hsv):
    """Hue and saturation of the most present colour family."""
    bins = [[0.0, 0.0, 0.0] for _ in range(BINS)]  # weight, hue, saturation
    for h, s, v in hsv:
        weight = s * v
        b = bins[int(h * BINS) % BINS]
        b[0] += weight
        b[1] += weight * h
        b[2] += weight * s
    weight, hue, sat = max(bins)
    # Almost colourless wallpaper: neutral glass.
    if weight / len(hsv) < 0.015:
        return 0.0, 0.0
    return hue / weight, sat / weight


def css(path):
    h, s = main_color(pixels(path))
    def color(sat, value):
        return "#" + "".join(f"{round(c * 255):02x}" for c in colorsys.hsv_to_rgb(h, sat, value))
    # Always a dark shade, so white text is readable on any wallpaper.
    return (f"@define-color glass_tint {color(min(s, 0.65), 0.27)};\n"
            f"@define-color glass_accent {color(min(s, 0.55), 1.0)};\n")


if sys.argv[1] == "--show":
    for wallpaper in sys.argv[2:]:
        print(os.path.basename(wallpaper), *css(wallpaper).split()[2::3])
    sys.exit()

new = css(sys.argv[1])
try:
    with open(CHOSEN) as file:
        old = file.read()
except FileNotFoundError:
    old = ""
if new != old:
    with open(CHOSEN, "w") as file:
        file.write(new)
    subprocess.run(["pkill", "-USR2", "-x", "waybar"])
    # Only with swaync running: the client would keep waiting for it.
    if subprocess.run(["pgrep", "-x", "swaync"], stdout=subprocess.DEVNULL).returncode == 0:
        subprocess.run(["swaync-client", "-rs", "-sw"], stdout=subprocess.DEVNULL)
    subprocess.run(["pkill", "-USR1", "-x", "kitty"])  # rereads kitty.conf
    subprocess.run(["hyprctl", "eval", "glass_border()"], stdout=subprocess.DEVNULL)  # hypr/modules/look.lua
    # SwayOSD only reads the colour on start; if turned off in the mixer, it stays off.
    if subprocess.run(["pkill", "-x", "swayosd-server"]).returncode == 0:
        subprocess.Popen([os.path.expanduser("~/.config/viegphunt/start_osd.sh")], start_new_session=True,
                         stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
