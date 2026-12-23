#!/usr/bin/env python3
"""Alt+Tab list. It only draws: hypr/modules/alttab.lua picks the window, sending
"show <n> <addresses>", "select <n>" and "hide" through the event socket."""
import json
import os
import socket

import gi

gi.require_version("Gtk", "3.0")
gi.require_version("GtkLayerShell", "0.1")
from gi.repository import Gio, GLib, Gtk, GtkLayerShell, Pango  # noqa: E402

COLUMNS = 8
HYPR = f"{os.environ['XDG_RUNTIME_DIR']}/hypr/{os.environ['HYPRLAND_INSTANCE_SIGNATURE']}"
CSS = """
@import url("file://HOME/.config/colors/colors.css");
@import url("file://HOME/.cache/glass.css");
window { background: transparent; }
/* Glass: almost transparent (Hyprland does the blur), lit from above. The margin
   leaves room for the shadow. */
.panel {
    margin: 40px;
    padding: 18px 18px 14px;
    border-radius: 28px;
    border: 1px solid alpha(@glass_accent, 0.30);
    background-image: linear-gradient(160deg, alpha(white, 0.16), alpha(white, 0.03) 45%, alpha(white, 0.07));
    background-color: alpha(@glass_tint, 0.60);
    box-shadow: inset 0 1px 0 alpha(white, 0.35), 0 10px 28px alpha(black, 0.28);
}
.item {
    padding: 14px;
    border-radius: 20px;
    border: 1px solid transparent;
    transition: all 140ms ease-out;
}
.item image { opacity: 0.75; -gtk-icon-shadow: 0 4px 8px alpha(black, 0.35); transition: opacity 140ms ease-out; }
.item.selected {
    border-color: alpha(@glass_accent, 0.45);
    background-image: linear-gradient(160deg, alpha(@glass_accent, 0.45), alpha(@glass_accent, 0.16));
    box-shadow: inset 0 1px 0 alpha(white, 0.45), 0 4px 14px alpha(black, 0.22);
}
.item.selected image { opacity: 1; }
.title {
    margin-top: 12px;
    color: white;
    font: 600 15px "Inter", "Adwaita Sans", "Noto Sans", sans-serif;
    text-shadow: 0 1px 3px alpha(black, 0.6);
}
""".replace("HOME", os.path.expanduser("~"))


def clients():
    with socket.socket(socket.AF_UNIX) as s:
        s.settimeout(1)
        s.connect(f"{HYPR}/.socket.sock")
        s.sendall(b"j/clients")
        data = b""
        while chunk := s.recv(65536):
            data += chunk
    return {c["address"]: c for c in json.loads(data)}


def icon_for(cls):
    for app in Gio.AppInfo.get_all():
        names = ((app.get_id() or "").removesuffix(".desktop"), app.get_startup_wm_class() or "")
        if cls.lower() in (n.lower() for n in names) and app.get_icon():
            return app.get_icon()
    return Gio.ThemedIcon.new_from_names([cls, cls.lower(), "application-x-executable"])


class Switcher(Gtk.Window):
    def __init__(self):
        super().__init__()
        GtkLayerShell.init_for_window(self)
        GtkLayerShell.set_namespace(self, "alttab")
        GtkLayerShell.set_layer(self, GtkLayerShell.Layer.OVERLAY)
        GtkLayerShell.set_keyboard_mode(self, GtkLayerShell.KeyboardMode.NONE)
        self.set_resizable(False)
        self.set_app_paintable(True)
        visual = self.get_screen().get_rgba_visual()
        if visual:
            self.set_visual(visual)
        self.css = Gtk.CssProvider()
        Gtk.StyleContext.add_provider_for_screen(
            self.get_screen(), self.css, Gtk.STYLE_PROVIDER_PRIORITY_USER)
        self.icons = {}
        self.items = []
        self.titles = []
        self.title = None

    def item(self, client):
        cls = client.get("class", "")
        if cls not in self.icons:
            self.icons[cls] = icon_for(cls)
        box = Gtk.Box()
        box.get_style_context().add_class("item")
        image = Gtk.Image.new_from_gicon(self.icons[cls], Gtk.IconSize.DIALOG)
        image.set_pixel_size(72)
        box.add(image)
        return box

    def show_list(self, index, addresses):
        if self.get_child():
            self.get_child().destroy()
        # Reloaded every time it opens: the colour follows the wallpaper.
        try:
            self.css.load_from_data(CSS.encode())
        except GLib.Error as error:  # without ~/.cache/glass.css, use the default
            print("alttab:", error, flush=True)
        info = clients()
        windows = [info.get(a, {}) for a in addresses]
        self.titles = [w.get("title") or w.get("class", "") for w in windows]
        self.items = [self.item(w) for w in windows]
        grid = Gtk.Grid(row_spacing=6, column_spacing=6, halign=Gtk.Align.CENTER)
        for i, item in enumerate(self.items):
            grid.attach(item, i % COLUMNS, i // COLUMNS, 1, 1)
        # Title of the chosen window only; it does not widen the panel.
        self.title = Gtk.Label(ellipsize=Pango.EllipsizeMode.END, max_width_chars=1, hexpand=True)
        self.title.get_style_context().add_class("title")
        panel = Gtk.Box(orientation=Gtk.Orientation.VERTICAL)
        panel.get_style_context().add_class("panel")
        panel.add(grid)
        panel.add(self.title)
        self.add(panel)
        self.select(index)
        self.show_all()

    def select(self, index):
        self.title.set_text(self.titles[index - 1])
        for i, item in enumerate(self.items, 1):
            style = item.get_style_context()
            (style.add_class if i == index else style.remove_class)("selected")

    def handle(self, line):
        event, _, data = line.partition(">>")
        if event != "custom" or not data.startswith("alttab "):
            return
        command, *args = data.split()[1:]
        if command == "show":
            self.show_list(int(args[0]), args[1].split(","))
        elif command == "select":
            self.select(int(args[0]))
        elif command == "hide":
            self.hide()


def main():
    switcher = Switcher()
    events = socket.socket(socket.AF_UNIX)
    events.connect(f"{HYPR}/.socket2.sock")
    pending = b""

    def read(*_):
        nonlocal pending
        chunk = events.recv(65536)
        if not chunk:  # Hyprland exited
            Gtk.main_quit()
            return False
        *lines, pending = (pending + chunk).split(b"\n")
        for line in lines:
            try:
                switcher.handle(line.decode(errors="replace"))
            except Exception as error:  # one error must not kill the list
                print("alttab:", error, flush=True)
        return True

    GLib.io_add_watch(events.fileno(), GLib.IO_IN | GLib.IO_HUP, read)
    Gtk.main()


main()
