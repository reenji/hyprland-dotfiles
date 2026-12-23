#!/usr/bin/env python3
"""Per-app volume mixer that drops down from the bar's right island.
Opening it again, clicking outside or pressing Esc closes it."""
import json
import os
import subprocess

import gi

gi.require_version("Gtk", "3.0")
gi.require_version("Gdk", "3.0")
gi.require_version("GtkLayerShell", "0.1")
from gi.repository import Gdk, Gio, GLib, Gtk, GtkLayerShell, Pango  # noqa: E402

HOME = os.path.expanduser("~")
SCRIPTS = f"{HOME}/.config/viegphunt"
DOCK = f"{HOME}/.cache/waybar-dock.css"  # imported by waybar/style.css
# While the panel is open, the island loses its bottom corner so both look like one.
DOCK_OPEN = ".modules-right { border-bottom-right-radius: 0; }\n"
EFFECTS_SINK = "easyeffects_sink"
CSS = """
@import url("file://HOME/.config/colors/colors.css");
@import url("file://HOME/.cache/glass.css");
window { background: transparent; }
* {
    font-family: "Inter", "JetBrainsMono Nerd Font";
    font-size: 13px;
    font-weight: 600;
}
/* Same glass as the bar (waybar/style.css); the top border is the island's. */
.panel {
    padding: 14px;
    border-radius: 0 0 16px 16px;
    border: 1px solid alpha(@glass_accent, 0.30);
    border-top-width: 0;
    background-image: linear-gradient(160deg, alpha(white, 0.10), alpha(white, 0.03) 45%, alpha(white, 0.07));
    background-color: alpha(@glass_tint, 0.60);
}
/* The content fades in while the glass comes down. */
.panel > * { opacity: 0; transition: opacity 180ms ease-out; }
.open .panel > * { opacity: 1; transition: opacity 320ms ease-out 80ms; }
label, .icon { color: white; text-shadow: 0 1px 3px alpha(black, 0.6); }
.section { color: alpha(white, 0.70); font-size: 11px; }
.line { min-height: 1px; background: alpha(@glass_accent, 0.15); }
button {
    padding: 6px 8px;
    border: 1px solid transparent;
    border-radius: 11px;
    background: transparent;
    box-shadow: none;
    transition: all 140ms ease-out;
}
button:hover, button:focus { background-color: alpha(@glass_accent, 0.18); }
button:checked {
    border-color: alpha(@glass_accent, 0.30);
    background-image: linear-gradient(160deg, alpha(@glass_accent, 0.45), alpha(@glass_accent, 0.16));
}
.muted image, .muted scale { opacity: 0.40; }
scale { padding: 6px 8px; }
scale trough {
    min-height: 6px;
    border: none;
    border-radius: 6px;
    background: alpha(white, 0.18);
}
scale highlight { min-height: 6px; border: none; border-radius: 6px; background: @glass_accent; }
scale slider {
    min-width: 16px;
    min-height: 16px;
    margin: -6px;
    border: none;
    border-radius: 16px;
    background: white;
    box-shadow: 0 1px 4px alpha(black, 0.4);
}
switch { border: none; border-radius: 14px; background: alpha(white, 0.18); }
switch:checked { background: alpha(@glass_accent, 0.55); }
switch slider { border: none; border-radius: 14px; background: white; box-shadow: none; }
""".replace("HOME", HOME)

try:
    with open(f"{HOME}/.config/dotfiles-lang") as file:
        PORTUGUESE = file.read().strip() == "pt"
except FileNotFoundError:
    PORTUGUESE = False


def t(english, portuguese):
    return portuguese if PORTUGUESE else english


def pactl(*args):
    result = subprocess.run(["pactl", *args], capture_output=True, text=True, errors="replace",
                            env={**os.environ, "LC_ALL": "C"})
    return result.stdout.strip()


def run(*command):
    """Starts a program that keeps running after the panel closes."""
    subprocess.Popen(command, start_new_session=True, stdin=subprocess.DEVNULL,
                     stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def percent(node):
    return max((c["value"] for c in node["volume"].values()), default=0) * 100 / 65536


def app_index():
    index = {}
    apps = Gio.AppInfo.get_all()
    for key in (lambda a: (a.get_id() or "").removesuffix(".desktop"),
                lambda a: a.get_startup_wm_class(), lambda a: a.get_name()):
        for app in apps:
            index.setdefault((key(app) or "").lower(), app)
    index.pop("", None)
    return index


def identify(props, index):
    """Name and icon of the app behind a sound. The executable comes first:
    Discord, for example, calls itself "WEBRTC VoiceEngine"."""
    name = props.get("application.name") or props.get("node.name") or "?"
    app = index.get(props.get("application.process.binary", "").lower())
    if app:
        name = app.get_name()
    else:
        app = index.get(name.lower()) or index.get(
            props.get("pipewire.access.portal.app_id", "").lower())
    if app and app.get_icon():
        return name, app.get_icon()
    icons = [props.get("application.icon_name"), name.lower(), "audio-x-generic"]
    return name, Gio.ThemedIcon.new_from_names([i for i in icons if i])


def group_streams(streams, index):
    """One row per app, even if it plays several sounds (browser tabs)."""
    groups = {}
    for stream in streams:
        name, icon = identify(stream["properties"], index)
        group = groups.setdefault(name, {"icon": icon, "ids": [], "volume": 0, "mute": True})
        group["ids"].append(str(stream["index"]))
        group["volume"] = max(group["volume"], percent(stream))
        group["mute"] = group["mute"] and stream["mute"]
    return groups


class Volume(Gtk.Box):
    """Icon (click to mute), name, slider and percentage."""

    def __init__(self, kind, name, icon):
        super().__init__(spacing=8)
        self.kind, self.ids, self.mute = kind, [], False
        self.updating, self.timer, self.touched = False, 0, 0
        image = Gtk.Image.new_from_gicon(icon, Gtk.IconSize.DND)
        image.set_pixel_size(28)
        self.button = Gtk.Button(image=image, valign=Gtk.Align.CENTER)
        self.button.connect("clicked", lambda _: self.set_mute(not self.mute))
        title = Gtk.Label(label=name, xalign=0, margin_start=8, max_width_chars=1,
                          ellipsize=Pango.EllipsizeMode.END)
        self.scale = Gtk.Scale.new_with_range(Gtk.Orientation.HORIZONTAL, 0, 100, 5)
        self.scale.set_draw_value(False)
        self.scale.get_accessible().set_name(name)
        self.scale.connect("value-changed", self.changed)
        self.number = Gtk.Label(width_chars=4, xalign=1)
        middle = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, hexpand=True)
        middle.add(title)
        middle.add(self.scale)
        self.add(self.button)
        self.add(middle)
        self.add(self.number)

    def update(self, ids, volume, mute):
        self.ids, self.mute = ids, mute
        style = self.get_style_context()
        (style.add_class if mute else style.remove_class)("muted")
        self.button.set_tooltip_text(t("Unmute", "Ativar o som") if mute else t("Mute", "Silenciar"))
        # While the slider is being dragged, its value beats the server's.
        if GLib.get_monotonic_time() - self.touched > 300_000:
            self.updating = True
            self.scale.set_value(volume)
            self.updating = False
            self.number.set_text(f"{volume:.0f}%")

    def changed(self, scale):
        if self.updating:
            return
        self.touched = GLib.get_monotonic_time()
        self.number.set_text(f"{scale.get_value():.0f}%")
        if not self.timer:
            self.timer = GLib.timeout_add(40, self.send)

    def send(self):
        self.timer = 0
        for i in self.ids:
            pactl(f"set-{self.kind}-volume", i, f"{self.scale.get_value():.0f}%")
        if self.mute:
            self.set_mute(False)
        return False

    def set_mute(self, mute):
        for i in self.ids:
            pactl(f"set-{self.kind}-mute", i, str(int(mute)))


class Panel(Gtk.ApplicationWindow):
    def __init__(self, app):
        super().__init__(application=app, title=t("Volume mixer", "Mixer de volume"))
        # Covers the whole screen, transparent, to notice clicks outside.
        GtkLayerShell.init_for_window(self)
        GtkLayerShell.set_namespace(self, "volume-panel")
        GtkLayerShell.set_layer(self, GtkLayerShell.Layer.OVERLAY)
        GtkLayerShell.set_exclusive_zone(self, -1)
        GtkLayerShell.set_keyboard_mode(self, GtkLayerShell.KeyboardMode.EXCLUSIVE)
        for edge in (GtkLayerShell.Edge.TOP, GtkLayerShell.Edge.BOTTOM,
                     GtkLayerShell.Edge.LEFT, GtkLayerShell.Edge.RIGHT):
            GtkLayerShell.set_anchor(self, edge, True)
        self.set_app_paintable(True)
        visual = self.get_screen().get_rgba_visual()
        if visual:
            self.set_visual(visual)
        css = Gtk.CssProvider()
        css.load_from_data(CSS.encode())
        Gtk.StyleContext.add_provider_for_screen(
            self.get_screen(), css, Gtk.STYLE_PROVIDER_PRIORITY_USER)
        self.connect("button-press-event", lambda *_: self.leave())
        self.connect("key-press-event",
                     lambda _, e: e.keyval == Gdk.KEY_Escape and self.leave())

        self.index = app_index()
        self.rows, self.outputs, self.queued = {}, {}, 0
        self.updating = False
        self.master = Volume("sink", "Volume", Gio.ThemedIcon.new("audio-volume-high"))
        self.apps = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=4)
        self.silence = Gtk.Label(label=t("No app is playing sound", "Nenhum app está tocando som"),
                                 margin=10, no_show_all=True)
        scroll = Gtk.ScrolledWindow(hscrollbar_policy=Gtk.PolicyType.NEVER,
                                    propagate_natural_height=True, max_content_height=430)
        scroll.add(self.apps)
        self.sinks = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=2)
        self.effects = self.switch(
            "easyeffects", "EasyEffects", t("Equalizer and effects", "Equalizador e efeitos"),
            lambda on: run(f"{SCRIPTS}/start_effects.sh") if on else run("easyeffects", "--quit"),
            lambda: run("easyeffects"))
        self.osd = self.switch(
            "preferences-desktop-display", "SwayOSD",
            t("Volume shown on screen", "Volume mostrado na tela"),
            lambda on: run(f"{SCRIPTS}/start_osd.sh") if on else run("pkill", "-x", "swayosd-server"))
        more = Gtk.Button(label=t("More sound options", "Mais opções de som"))
        more.connect("clicked", lambda _: (run(f"{SCRIPTS}/mixer.sh"), self.leave()))

        panel = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=8, width_request=400)
        panel.get_style_context().add_class("panel")
        for child in (self.master, self.line(), self.section(t("Apps", "Aplicativos")), self.silence,
                      scroll, self.line(), self.section(t("Play sound on", "Saída de som")),
                      self.sinks, self.line(), self.effects, self.osd, more):
            panel.add(child)
        # Clicks inside the panel stop here and never reach the window.
        inside = Gtk.EventBox()
        inside.connect("button-press-event", lambda *_: True)
        inside.add(panel)
        # Touches the bar's island (.modules-right margins in waybar/style.css).
        self.slide = Gtk.Revealer(transition_type=Gtk.RevealerTransitionType.SLIDE_DOWN,
                                  transition_duration=380, halign=Gtk.Align.END,
                                  valign=Gtk.Align.START, margin_top=46, margin_end=8)
        self.slide.add(inside)
        self.add(self.slide)

        self.refresh()
        self.show_all()
        with open(DOCK, "w") as file:
            file.write(DOCK_OPEN)
        GLib.idle_add(self.enter)

        self.events = subprocess.Popen(["pactl", "subscribe"], stdout=subprocess.PIPE,
                                       env={**os.environ, "LC_ALL": "C"})
        GLib.io_add_watch(self.events.stdout.fileno(), GLib.IO_IN | GLib.IO_HUP, self.on_event)

    def line(self):
        line = Gtk.Box()
        line.get_style_context().add_class("line")
        return line

    def section(self, text):
        label = Gtk.Label(label=text, xalign=0, margin_start=8)
        label.get_style_context().add_class("section")
        return label

    def switch(self, icon, name, about, toggle, open_app=None):
        image = Gtk.Image.new_from_icon_name(icon, Gtk.IconSize.DND)
        image.set_pixel_size(28)
        text = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, valign=Gtk.Align.CENTER)
        text.add(Gtk.Label(label=name, xalign=0))
        text.add(self.section(about))
        text.get_children()[1].set_margin_start(0)
        content = Gtk.Box(spacing=12)
        content.add(image)
        content.add(text)
        row = Gtk.Box(spacing=8)
        if open_app:
            button = Gtk.Button(hexpand=True, tooltip_text=t("Open", "Abrir"))
            button.add(content)
            button.connect("clicked", lambda _: (open_app(), self.leave()))
            row.add(button)
        else:
            content.set_property("margin", 6)
            content.set_margin_start(9)
            content.set_hexpand(True)
            row.add(content)
        row.toggle = Gtk.Switch(valign=Gtk.Align.CENTER)
        row.toggle.get_accessible().set_name(name)
        row.toggle.connect("notify::active",
                           lambda s, _: None if self.updating else toggle(s.get_active()))
        row.add(row.toggle)
        return row

    def on_event(self, fd, condition):
        data = os.read(fd, 65536)
        if not data:  # the sound server went down
            return False
        # Every pactl call raises "client" events: following them would never end.
        if (b"sink" in data or b"server" in data) and not self.queued:
            self.queued = GLib.timeout_add(60, self.refresh)
        return True

    def refresh(self):
        self.queued = 0
        try:
            sinks = json.loads(pactl("-f", "json", "list", "sinks"))
            streams = json.loads(pactl("-f", "json", "list", "sink-inputs"))
        except json.JSONDecodeError as error:  # sound server restarting
            print("volume_panel:", error, flush=True)
            return False
        default = pactl("get-default-sink")
        self.updating = True
        self.effects.toggle.set_active(any(s["name"] == EFFECTS_SINK for s in sinks))
        self.osd.toggle.set_active(subprocess.run(["pgrep", "-x", "swayosd-server"],
                                                  stdout=subprocess.DEVNULL).returncode == 0)
        self.show_outputs([s for s in sinks if s["name"] != EFFECTS_SINK], default)
        self.updating = False

        groups = group_streams(streams, self.index)
        for name in self.rows.keys() - groups.keys():
            self.rows.pop(name).destroy()
        for name, group in groups.items():
            if name not in self.rows:
                self.rows[name] = Volume("sink-input", name, group["icon"])
                self.apps.add(self.rows[name])
                self.rows[name].show_all()
            self.rows[name].update(group["ids"], group["volume"], group["mute"])
        for position, name in enumerate(sorted(self.rows, key=str.lower)):
            self.apps.reorder_child(self.rows[name], position)
        self.silence.set_visible(not groups)
        return False

    def show_outputs(self, sinks, default):
        for sink in sinks:
            if sink["name"] == default:
                self.master.update([default], percent(sink), sink["mute"])
        names = {s["name"]: s["description"] for s in sinks}
        if names != self.outputs:
            self.outputs = names
            for child in self.sinks.get_children():
                child.destroy()
            group = None
            for sink in sinks:
                hdmi = "hdmi" in sink["name"]
                content = Gtk.Box(spacing=10)
                content.add(Gtk.Image.new_from_icon_name(
                    "video-display" if hdmi else "audio-headphones", Gtk.IconSize.LARGE_TOOLBAR))
                content.add(Gtk.Label(label=sink["description"], xalign=0, hexpand=True,
                                      max_width_chars=1, ellipsize=Pango.EllipsizeMode.END))
                button = Gtk.RadioButton(group=group, draw_indicator=False,
                                         tooltip_text=sink["description"])
                button.name_of_sink = sink["name"]
                button.add(content)
                button.connect("toggled", self.choose_output)
                group = group or button
                self.sinks.add(button)
            self.sinks.show_all()
        for button in self.sinks.get_children():
            if button.name_of_sink == default:
                button.set_active(True)

    def choose_output(self, button):
        if button.get_active() and not self.updating:
            pactl("set-default-sink", button.name_of_sink)

    def enter(self):
        self.get_style_context().add_class("open")
        self.slide.set_reveal_child(True)
        return False

    def leave(self):
        self.get_style_context().remove_class("open")
        self.slide.set_transition_duration(260)
        self.slide.set_reveal_child(False)
        GLib.timeout_add(280, self.destroy)
        return True


class Mixer(Gtk.Application):
    """Single instance: opening it again closes the open one."""

    def __init__(self):
        super().__init__(application_id="io.github.reenji.VolumePanel")
        self.panel = None

    def do_activate(self):
        if self.panel:
            self.panel.leave()
        else:
            Gtk.Settings.get_default().set_property("gtk-enable-animations", True)
            self.panel = Panel(self)

    def do_shutdown(self):
        if self.panel:
            self.panel.events.terminate()
        open(DOCK, "w").close()
        Gtk.Application.do_shutdown(self)


def check():
    """volume_panel.py --check: checks the grouping by app."""
    def stream(index, value, mute, **props):
        return {"index": index, "mute": mute, "volume": {"mono": {"value": value}},
                "properties": {k.replace("_", "."): v for k, v in props.items()}}
    groups = group_streams([
        stream(1, 65536, True, application_name="Tab"),
        stream(2, 32768, False, application_name="Tab"),
        stream(3, 0, True, node_name="loose"),
    ], {})
    assert list(groups) == ["Tab", "loose"]
    assert groups["Tab"]["ids"] == ["1", "2"] and groups["Tab"]["volume"] == 100
    assert not groups["Tab"]["mute"] and groups["loose"]["mute"]


if __name__ == "__main__":
    import sys
    if sys.argv[1:] == ["--check"]:
        check()
    else:
        Mixer().run()
