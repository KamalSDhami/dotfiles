#!/usr/bin/env python3
"""Real appmenus for XWayland apps.

Owns com.canonical.AppMenu.Registrar on the session bus. Qt and GTK apps running under XWayland register
their dbusmenu there. The bar asks for the focused app's menu by pid; this prints it as one JSON line.

stdin:   layout <pid>      print that app's menus
         event <pid> <id>  click a menu item
stdout:  {"pid": N, "menus": [{"title": "File", "items": [...]}]}   (empty "menus" when the app has none)
"""
import json
import sys

import gi
gi.require_version("Gio", "2.0")
from gi.repository import Gio, GLib

XML = """<node><interface name="com.canonical.AppMenu.Registrar">
<method name="RegisterWindow"><arg type="u" name="windowId" direction="in"/><arg type="o" name="menuObjectPath" direction="in"/></method>
<method name="UnregisterWindow"><arg type="u" name="windowId" direction="in"/></method>
<method name="GetMenuForWindow"><arg type="u" name="windowId" direction="in"/><arg type="s" name="service" direction="out"/><arg type="o" name="menuObjectPath" direction="out"/></method>
</interface></node>"""

MODS = {"Control": "CTRL", "Ctrl": "CTRL", "Alt": "ALT", "Shift": "SHIFT", "Super": "SUPER", "Meta": "SUPER"}
KEYS = {"+": "plus", "-": "minus", "=": "equal", ",": "comma", ".": "period", "/": "slash", " ": "space", "Del": "Delete", "Ins": "Insert",
        "Esc": "Escape", "Backspace": "BackSpace", "PgUp": "Page_Up", "PgDown": "Page_Down", "Enter": "Return"}

windows = {}   # window id -> (bus name, object path)
conn = None


def out(obj):
    sys.stdout.write(json.dumps(obj) + "\n")
    sys.stdout.flush()


def pid_of(name):
    try:
        r = conn.call_sync("org.freedesktop.DBus", "/org/freedesktop/DBus", "org.freedesktop.DBus",
                           "GetConnectionUnixProcessID", GLib.Variant("(s)", (name,)), None, Gio.DBusCallFlags.NONE, 500, None)
        return r.unpack()[0]
    except GLib.Error:
        return 0


def handle(conn_, sender, path, iface, method, params, inv):
    if method == "RegisterWindow":
        wid, mpath = params.unpack()
        windows[wid] = (sender, mpath)
        Gio.bus_watch_name_on_connection(conn, sender, Gio.BusNameWatcherFlags.NONE, None,
                                         lambda c, n, w=wid: windows.pop(w, None))
        inv.return_value(None)
    elif method == "UnregisterWindow":
        windows.pop(params.unpack()[0], None)
        inv.return_value(None)
    else:
        name, mpath = windows.get(params.unpack()[0], ("", "/"))
        inv.return_value(GLib.Variant("(so)", (name, mpath)))


def shortcut(props):
    sc = props.get("shortcut")
    if not sc or not sc[0]:
        return ""
    parts = list(sc[0])
    key = KEYS.get(parts[-1], parts[-1])
    return "+".join([MODS.get(m, m.upper()) for m in parts[:-1]] + [key])


def convert(node, fetch):
    nid, props, kids = node
    label = props.get("label", "").replace("__", "\0").replace("_", "").replace("\0", "_")
    if props.get("type") == "separator":
        return "-"
    if props.get("visible") is False:
        return None
    item = {"label": label, "event": nid}
    if props.get("enabled") is False:
        item["disabled"] = True
    if props.get("toggle-state") == 1:
        item["checked"] = True
    sc = shortcut(props)
    if sc:
        item["keysHint"] = sc
    if not kids and props.get("children-display") == "submenu":
        kids = fetch(nid)
    if kids:
        item["sub"] = [c for c in (convert(k, fetch) for k in kids) if c is not None]
    return item


def call(name, path, method, sig, args):
    return conn.call_sync(name, path, "com.canonical.dbusmenu", method, GLib.Variant(sig, args), None,
                          Gio.DBusCallFlags.NONE, 1500, None)


def layout(pid):
    menus = []
    for wid in reversed(list(windows)):
        name, path = windows[wid]
        if pid_of(name) != pid:
            continue
        try:
            def fetch(nid, name=name, path=path):
                call(name, path, "AboutToShow", "(i)", (nid,))
                return call(name, path, "GetLayout", "(iias)", (nid, -1, [])).unpack()[1][2]
            call(name, path, "AboutToShow", "(i)", (0,))
            _rev, root = call(name, path, "GetLayout", "(iias)", (0, -1, [])).unpack()
            for top in root[2]:
                item = convert(top, fetch)
                if isinstance(item, dict) and item.get("sub") is not None:
                    menus.append({"title": item["label"], "items": item["sub"]})
        except GLib.Error as e:
            sys.stderr.write("appmenu-bridge: %s\n" % e.message)
            continue
        if menus:
            break
    out({"pid": pid, "menus": menus})


def click(pid, nid):
    for wid in reversed(list(windows)):
        name, path = windows[wid]
        if pid_of(name) == pid:
            call(name, path, "Event", "(isvu)", (nid, "clicked", GLib.Variant("i", 0), 0))
            return


def on_stdin(fd, cond):
    line = sys.stdin.readline()
    if not line:
        loop.quit()
        return False
    p = line.split()
    try:
        if p[0] == "layout":
            layout(int(p[1]))
        elif p[0] == "event":
            click(int(p[1]), int(p[2]))
    except (IndexError, ValueError):
        pass
    return True


def acquired(c, name):
    global conn
    conn = c
    c.register_object("/com/canonical/AppMenu/Registrar", Gio.DBusNodeInfo.new_for_xml(XML).interfaces[0], handle, None, None)


loop = GLib.MainLoop()
Gio.bus_own_name(Gio.BusType.SESSION, "com.canonical.AppMenu.Registrar", Gio.BusNameOwnerFlags.NONE, acquired, None, lambda *a: loop.quit())
GLib.io_add_watch(sys.stdin.fileno(), GLib.IO_IN | GLib.IO_HUP, on_stdin)
loop.run()
