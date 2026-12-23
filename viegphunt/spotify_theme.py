#!/usr/bin/env python3
"""Builds the Vidro ("glass") theme for Spotify (Spicetify) from the wallpaper.
Usage: spotify_theme.py <still image> [output folder, only for testing]
A running Spotify is not restarted: the new colours show up when it is reopened."""
import base64
import colorsys
import os
import re
import shutil
import subprocess
import sys

HERE = os.path.dirname(os.path.realpath(__file__))
CONFIG = os.path.expanduser("~/.config/spicetify")
THEME = CONFIG + "/Themes/Vidro"
BINS = 24
SIZE = "scale=960:540:force_original_aspect_ratio=increase,crop=960:540,gblur=sigma=14"


def ffmpeg(image, filters, *output):
    return subprocess.run(["ffmpeg", "-v", "error", "-i", image, "-vf", filters, "-frames:v", "1", *output, "-"],
                          stdin=subprocess.DEVNULL, capture_output=True, check=True).stdout


def pixels(image, filters):
    raw = ffmpeg(image, filters + ",format=rgb24", "-f", "rawvideo")
    return [tuple(c / 255 for c in raw[i:i + 3]) for i in range(0, len(raw) - 2, 3)]


def accent(image):
    """Most common vivid colour. Almost colourless wallpaper: light grey."""
    points = pixels(image, "scale=320:180")
    bins = [[0.0, 0.0, 0.0, 0.0] for _ in range(BINS)]  # weight, r, g, b
    for rgb in points:
        h, s, v = colorsys.rgb_to_hsv(*rgb)
        if s > 0.45 and v > 0.35:
            b = bins[round(h * BINS) % BINS]
            b[0] += s * v
            for i in range(3):
                b[i + 1] += s * v * rgb[i]
    weight, *rgb = max(bins)
    if weight / len(points) < 0.002:
        return 0.0, 0.0
    h, s, _ = colorsys.rgb_to_hsv(*(c / weight for c in rgb))
    return h, min(max(s, 0.45), 0.62)


def wall(image):
    """Blurred wallpaper, dark enough for white text."""
    light = sorted(0.21 * r + 0.72 * g + 0.07 * b for r, g, b in pixels(image, SIZE + ",scale=64:36"))
    dim = min(0.85, 0.40 / max(light[int(len(light) * 0.95)], 0.01))
    # Saturates and darkens directly in RGB: in YUV the greys turn greenish.
    sat, luma = 1.25, (0.21, 0.72, 0.07)
    mix = ":".join(f"{o}{i}={dim * (luma[k] * (1 - sat) + (sat if o == i else 0)):.4f}"
                   for o in "rgb" for k, i in enumerate("rgb"))
    jpg = ffmpeg(image, f"{SIZE},format=rgb24,colorchannelmixer={mix},scale=out_range=pc,format=yuvj444p",
                 "-c:v", "mjpeg", "-q:v", "4", "-f", "image2pipe")
    return base64.b64encode(jpg).decode()


def tint():
    """Colour of the bar glass (glass_colors.py), darker."""
    try:
        with open(os.path.expanduser("~/.cache/glass.css")) as file:
            color = re.search(r"glass_tint #(\w{6})", file.read())[1]
    except (OSError, TypeError):
        color = "454545"
    return [round(int(color[i:i + 2], 16) * 0.36) for i in (0, 2, 4)]


def scheme(image, base):
    h, s = accent(image)

    def button(value, sat=1.0):
        return "".join(f"{round(c * 255):02x}" for c in colorsys.hsv_to_rgb(h, s * sat, value))

    def panel(add):
        return "".join(f"{min(c + add, 255):02x}" for c in base)

    colors = {
        "text": "ffffff", "subtext": "c4c4c8",
        "main": panel(0), "sidebar": panel(0), "player": panel(0),
        "main-elevated": panel(14), "card": panel(18), "highlight": panel(22),
        "notification": panel(25), "highlight-elevated": panel(32), "tab-active": panel(36),
        "shadow": "000000", "selected-row": "d8d8dc",
        "button": button(0.94), "button-active": button(1.0, 0.85), "button-disabled": "5a5a60",
        "notification-error": "c9302c", "misc": "7f7f86",
    }
    return "[Wallpaper]\n" + "".join(f"{key:<18} = {value}\n" for key, value in colors.items())


def write(path, text):
    """Writes only if it changed; tells whether it wrote."""
    try:
        with open(path) as file:
            if file.read() == text:
                return False
    except FileNotFoundError:
        pass
    with open(path, "w") as file:
        file.write(text)
    return True


image = sys.argv[1]
out = sys.argv[2] if len(sys.argv) > 2 else THEME
# Hyprland may not have the Spicetify folder in its PATH.
spicetify = shutil.which("spicetify") or os.path.expanduser("~/.spicetify/spicetify")
if out == THEME and not (os.access(spicetify, os.X_OK) and os.path.isdir(CONFIG)):
    sys.exit()

base = tint()
with open(HERE + "/spotify_theme.css") as file:
    css = file.read()
css += f"\n:root {{\n    --tint: {', '.join(map(str, base))};\n    --wall: url(\"data:image/jpeg;base64,{wall(image)}\");\n}}\n"
os.makedirs(out, exist_ok=True)
changed = [write(out + "/color.ini", scheme(image, base)), write(out + "/user.css", css)]

# Only touches the Spotify files if this is the chosen theme.
if out == THEME and any(changed):
    with open(CONFIG + "/config-xpui.ini") as file:
        chosen = re.search(r"^current_theme\s*=\s*Vidro\s*$", file.read(), re.M)
    if chosen:
        subprocess.run([spicetify, "-q", "-n", "refresh"], stdin=subprocess.DEVNULL, timeout=30)
