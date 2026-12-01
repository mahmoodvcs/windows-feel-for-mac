#!/usr/bin/env python3
"""
Generates karabiner/rules.json, the Karabiner-Elements rules for Windows feel for Mac.

Edit this file, then run `python3 karabiner/generate.py` and re-run install.sh.
Rule order matters: Karabiner uses the first manipulator that matches a key press.

Key ideas
  * Left Ctrl acts like Windows Ctrl (Ctrl+C -> Cmd+C ...). Right Ctrl stays a real
    Mac Ctrl, so you always have an escape hatch (e.g. Ctrl+C in a VS Code terminal).
  * Win-key shortcuts (Win+E, Win+D, Win+arrows ...) are sent to Hammerspoon as
    Ctrl+Opt+Cmd+<key> ("WIN" below). Hammerspoon does the actual work.
  * On the MacBook's own keyboard the bottom-left keys are rearranged to match a
    Windows laptop: Ctrl, Fn, Win, Alt.
  * Nothing is changed inside VMs / Remote Desktop, so Windows gets real keys there.
"""
import json
import pathlib

# --------------------------------------------------------------------------- apps
TERMINALS = [
    r"^com\.apple\.Terminal$",
    r"^com\.googlecode\.iterm2$",
    r"^com\.mitchellh\.ghostty$",
    r"^io\.alacritty$",
    r"^org\.alacritty$",
    r"^net\.kovidgoyal\.kitty$",
    r"^com\.github\.wez\.wezterm$",
    r"^dev\.warp\.Warp-Stable$",
    r"^co\.zeit\.hyper$",
]
# Remote desktops and virtual machines: keys go to the guest untouched.
# Keep in sync with passthroughApps in hammerspoon/windows-feel-for-mac/config.lua.
REMOTE = [
    r"^com\.microsoft\.rdc\.",            # Windows App / Microsoft Remote Desktop
    r"^com\.vmware\.fusion$",
    r"^com\.vmware\.horizon",
    r"^com\.omnissa\.horizon",
    r"^com\.parallels\.",
    r"^com\.utmapp\.UTM$",
    r"^org\.virtualbox\.app\.VirtualBoxVM$",
    r"^com\.citrix\.receiver\.icaviewer\.mac$",
]
BROWSERS = [
    r"^com\.google\.Chrome",
    r"^com\.apple\.Safari",
    r"^org\.mozilla\.firefox",
    r"^com\.microsoft\.edgemac",
    r"^com\.brave\.Browser",
    r"^company\.thebrowser\.Browser$",   # Arc
    r"^com\.vivaldi\.Vivaldi$",
    r"^com\.operasoftware\.Opera",
]
CODE_EDITORS = [
    r"^com\.microsoft\.VSCode",
    r"^com\.todesktop\.230313mzl4w4u92$",  # Cursor
    r"^com\.vscodium$",
]
FINDER = [r"^com\.apple\.finder$"]

# ----------------------------------------------------------------------- helpers
WIN = ["left_control", "left_option", "left_command"]  # what Hammerspoon listens for
SPOTLIGHT = {"key_code": "spacebar", "modifiers": ["left_command"]}
INPUT_SOURCE = {"key_code": "spacebar", "modifiers": WIN}  # set by macos/defaults.sh


def app_if(apps):
    return {"type": "frontmost_application_if", "bundle_identifiers": apps}


def app_unless(apps):
    return {"type": "frontmost_application_unless", "bundle_identifiers": apps}


BUILT_IN = {"type": "device_if", "identifiers": [{"is_built_in_keyboard": True}]}
NOT_REMOTE = app_unless(REMOTE)


def k(code, *mods):
    out = {"key_code": code}
    if mods:
        out["modifiers"] = list(mods)
    return out


def src(code, mandatory=(), optional=()):
    out = {"key_code": code}
    mods = {}
    if mandatory:
        mods["mandatory"] = list(mandatory)
    if optional:
        mods["optional"] = list(optional)
    if mods:
        out["modifiers"] = mods
    return out


def m(frm, to=None, conditions=(), **extra):
    out = {"type": "basic", "from": frm}
    if to is not None:
        out["to"] = to if isinstance(to, list) else [to]
    if conditions:
        out["conditions"] = list(conditions)
    out.update(extra)
    return out


def rule(description, manipulators):
    return {"description": "Windows feel: " + description, "manipulators": manipulators}


def shell(cmd):
    return {"shell_command": cmd}


rules = []

# ------------------------------------------------------ 1. MacBook keyboard layout
# MacBook bottom-left:  fn | control | option | command | space | command | option
# Windows laptop:       Ctrl | Fn    | Win    | Alt     | space | Alt     | Ctrl
rules.append(rule("MacBook keyboard: Windows laptop modifier order (Ctrl Fn Win Alt)", [
    m(src("fn", optional=["any"]), k("left_control"), [BUILT_IN]),
    m(src("left_control", optional=["any"]), k("fn"), [BUILT_IN]),
    # option (Win position) -> command, tap alone opens Spotlight like the Start menu
    m(src("left_option", optional=["any"]), k("left_command"), [BUILT_IN, NOT_REMOTE],
      to_if_alone=[SPOTLIGHT]),
    m(src("left_option", optional=["any"]), k("left_command"), [BUILT_IN]),
    m(src("left_command", optional=["any"]), k("left_option"), [BUILT_IN]),
    m(src("right_command", optional=["any"]), k("right_option"), [BUILT_IN]),
    m(src("right_option", optional=["any"]), k("right_control"), [BUILT_IN]),
]))

# ----------------------------------------------------- 2. Win key alone = Start
rules.append(rule("Win key alone opens Spotlight (Start menu)", [
    m(src("left_command", optional=["any"]), k("left_command"), [NOT_REMOTE],
      to_if_alone=[SPOTLIGHT]),
]))

# ----------------------------------------------------------- 3. Win shortcuts
win = []
# specific ones first
win.append(m(src("s", ["command", "shift"]), k("4", "left_control", "left_shift", "left_command"),
             [NOT_REMOTE]))                                   # Win+Shift+S: snip to clipboard
for key in ("period", "semicolon"):
    win.append(m(src(key, ["command"]), k("spacebar", "left_control", "left_command"),
                 [NOT_REMOTE]))                               # Win+. : emoji
for key in ("r", "s", "q"):
    win.append(m(src(key, ["command"]), SPOTLIGHT, [NOT_REMOTE]))  # Run / Search
win.append(m(src("spacebar", ["command"], ["shift"]), INPUT_SOURCE, [NOT_REMOTE]))  # Win+Space
for arrow in ("left_arrow", "right_arrow"):
    win.append(m(src(arrow, ["command", "control"]), k(arrow, "left_control"),
                 [NOT_REMOTE]))                               # Win+Ctrl+←/→ virtual desktops
# everything Hammerspoon handles: Win+<key> -> Ctrl+Opt+Cmd+<key> (Shift passes through)
for key in ["e", "d", "l", "m", "i", "v", "tab",
            "left_arrow", "right_arrow", "up_arrow", "down_arrow",
            *[str(n) for n in range(1, 10)]]:
    win.append(m(src(key, ["command"], ["shift"]), k(key, *WIN), [NOT_REMOTE]))
rules.append(rule("Windows-key shortcuts (Win+E, Win+D, Win+L, Win+arrows, Win+1..9 ...)", win))

# ------------------------------------------------------------ 4. language switch
rules.append(rule("Alt+Shift switches keyboard language", [
    m(src("left_shift", ["left_option"]), k("left_shift"), [NOT_REMOTE], to_if_alone=[INPUT_SOURCE]),
    m(src("left_option", ["left_shift"]), k("left_option"), [NOT_REMOTE], to_if_alone=[INPUT_SOURCE]),
]))

# ------------------------------------------------------------------- 5. system
rules.append(rule("System keys (Ctrl+Shift+Esc, Ctrl+Alt+Del, PrtScn, F11)", [
    m(src("escape", ["left_control", "shift"]), shell("open -a 'Activity Monitor'"), [NOT_REMOTE]),
    m(src("delete_forward", ["control", "option"]), k("escape", "left_command", "left_option"),
      [NOT_REMOTE]),
    m(src("delete_or_backspace", ["control", "option"]), k("escape", "left_command", "left_option"),
      [NOT_REMOTE]),
    m(src("print_screen", optional=["any"]), k("5", "left_command", "left_shift"), [NOT_REMOTE]),
    m(src("f11"), k("f", "left_control", "left_command"), [NOT_REMOTE]),  # full screen
]))

# --------------------------------------------------------- 6. terminal clipboard
rules.append(rule("Terminals: Ctrl+Shift+C / Ctrl+Shift+V copy and paste", [
    m(src("c", ["left_control", "shift"]), k("c", "left_command"), [app_if(TERMINALS)]),
    m(src("v", ["left_control", "shift"]), k("v", "left_command"), [app_if(TERMINALS)]),
]))

rules.append(rule("Ctrl+Insert / Shift+Insert copy and paste", [
    m(src("insert", ["control"]), k("c", "left_command"), [NOT_REMOTE]),
    m(src("insert", ["shift"]), k("v", "left_command"), [NOT_REMOTE]),
]))

# --------------------------------------------------------- 7. Ctrl shortcuts
NOT_CTRL_APPS = app_unless(TERMINALS + REMOTE)
ctrl = [
    m(src("y", ["left_control"]), k("z", "left_command", "left_shift"), [NOT_CTRL_APPS]),  # redo
    m(src("f4", ["left_control"]), k("w", "left_command"), [NOT_CTRL_APPS]),               # close tab
]
CTRL_KEYS = list("abcdefgijklnoprstuvwxz") + [str(n) for n in range(10)] + [
    "equal_sign", "hyphen", "comma", "slash", "open_bracket", "close_bracket", "return_or_enter",
]
for key in CTRL_KEYS:
    conds = [NOT_CTRL_APPS]
    if key == "g":  # VS Code: Ctrl+G is already "go to line" on the Mac
        conds.append(app_unless(CODE_EDITORS))
    ctrl.append(m(src(key, ["left_control"], ["shift"]), k(key, "left_command"), conds))
rules.append(rule("Left Ctrl works like Windows Ctrl (copy, paste, save, undo, tabs ...)", ctrl))

# ----------------------------------------------------------- 8. text navigation
nav = []
for arrow in ("left_arrow", "right_arrow"):
    nav.append(m(src(arrow, ["left_control"], ["shift"]), k(arrow, "left_option"), [NOT_REMOTE]))
nav.append(m(src("delete_or_backspace", ["left_control"]), k("delete_or_backspace", "left_option"),
             [NOT_REMOTE]))
nav.append(m(src("delete_forward", ["left_control"]), k("delete_forward", "left_option"),
             [NOT_REMOTE]))
rules.append(rule("Ctrl+arrows jump words, Ctrl+Backspace/Delete delete words", nav))

# --------------------------------------------------------------- 9. browsers
rules.append(rule("Browsers: Alt+←/→ back/forward, Alt+D address bar, F5 reload, Ctrl+H history", [
    m(src("left_arrow", ["option"]), k("open_bracket", "left_command"), [app_if(BROWSERS)]),
    m(src("right_arrow", ["option"]), k("close_bracket", "left_command"), [app_if(BROWSERS)]),
    m(src("d", ["option"]), k("l", "left_command"), [app_if(BROWSERS)]),
    m(src("f5"), k("r", "left_command"), [app_if(BROWSERS)]),
    m(src("f5", ["control"]), k("r", "left_command", "left_shift"), [app_if(BROWSERS)]),
    m(src("h", ["left_control"]), k("y", "left_command"), [app_if(BROWSERS)]),
]))

# ----------------------------------------------------------------- 10. Finder
# (Enter, F2, Delete, Backspace, cut/paste are in Hammerspoon: they need to know
#  whether you are renaming a file, which Karabiner cannot see.)
rules.append(rule("Finder: Alt+↑ parent folder, Alt+←/→ back/forward, Alt+Enter properties", [
    m(src("up_arrow", ["option"]), k("up_arrow", "left_command"), [app_if(FINDER)]),
    m(src("left_arrow", ["option"]), k("open_bracket", "left_command"), [app_if(FINDER)]),
    m(src("right_arrow", ["option"]), k("close_bracket", "left_command"), [app_if(FINDER)]),
    m(src("return_or_enter", ["option"]), k("i", "left_command"), [app_if(FINDER)]),
]))

out = {"title": "Windows feel for Mac: Windows-style keyboard", "rules": rules}
path = pathlib.Path(__file__).with_name("rules.json")
path.write_text(json.dumps(out, indent=2) + "\n", encoding="utf-8", newline="\n")
print(f"wrote {path} ({len(rules)} rules, "
      f"{sum(len(r['manipulators']) for r in rules)} key mappings)")
