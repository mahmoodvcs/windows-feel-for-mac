# MacPort

Makes macOS behave like Windows: keyboard shortcuts, window snapping, Alt+Tab by window, Explorer-style Finder, clipboard history, and the mouse wheel.

It uses three free, open-source apps plus system settings:

| Part | What it does |
|---|---|
| **Karabiner-Elements** | Rewrites keys: Ctrl→Cmd shortcuts, Win key, Home/End helpers, MacBook modifier order |
| **Hammerspoon** | Window snapping, Alt+F4, Win+E/D/L/M/V/1-9, Finder behaviour, mouse |
| **AltTab** | Alt+Tab through every window, including minimised ones |
| `macos/defaults.sh` | Finder, Dock, keyboard, trackpad and screenshot settings |
| `macos/DefaultKeyBinding.dict` | Home/End/PageUp/PageDown in native text fields |

Other useful apps, and the ones to avoid because they clash with MacPort, are in [APPS.md](APPS.md).

## Install

Copy this folder to the Mac, for example `~/MacPort`. Keep it there: Hammerspoon loads its config from it. Then run:

```bash
cd ~/MacPort
bash install.sh
```

Then grant the permissions the script lists, and log out and back in once. Re-running the script is safe. Options: `--no-apps` (you installed the apps yourself), `--no-defaults` (skip system settings). Anything changed is backed up to `~/.macport-backup/`. `bash uninstall.sh` removes MacPort.

## Keyboard layout

* **Windows keyboard:** use it as it is. Ctrl, Win and Alt do what they do on Windows.
* **MacBook keyboard:** the bottom-left keys are rearranged to match a Windows laptop:
  `fn control option command` → **Ctrl Fn Win Alt**. On the right side, `command option` → **Alt Ctrl**.
* **Left Ctrl** = Windows Ctrl. **Right Ctrl** = real Mac Ctrl, for when you need it (for example Ctrl+C in a terminal inside an editor).
* Do **not** change "Modifier Keys" in System Settings.

## Cheat sheet

### Text
| Keys | Action |
|---|---|
| Ctrl+C / X / V / Z / Y / A / S / F / P / N / O / W / T … | as on Windows |
| Home / End, Shift+Home / End | start / end of line (select) |
| Ctrl+Home / End | start / end of document |
| Ctrl+← / → (+Shift) | jump (select) by word |
| Ctrl+Backspace / Ctrl+Delete | delete word |
| Ctrl+Insert / Shift+Insert | copy / paste |
| Ctrl+Shift+C / V | copy / paste in terminals (Ctrl+C stays "interrupt" there) |
| Alt+Shift or Win+Space | switch keyboard language |

### Windows and apps
| Keys | Action |
|---|---|
| Alt+Tab / Alt+Shift+Tab | switch **windows** (AltTab) |
| Alt+F4 | close window; quits the app if it was the last one. On the desktop it opens the shut-down dialog |
| Ctrl+F4 | close tab |
| Win | Spotlight (Start / search) |
| Win+R, Win+S | Spotlight |
| Win+← / → / ↑ / ↓ | snap left / right, maximise, restore or minimise (quarters supported) |
| Win+Shift+← / → | move window to the other monitor |
| Win+D | show desktop |
| Win+M / Win+Shift+M | minimise all / restore |
| Win+Tab | Mission Control (Task View) |
| Win+Ctrl+← / → | previous / next desktop |
| Win+1 … 9 | open taskbar app N; press again to cycle its windows (set the list in `hammerspoon/macport/config.lua`) |
| Win+E | new Finder window |
| Win+L | lock |
| Win+I | System Settings |
| Win+V | clipboard history |
| Win+. | emoji |
| Win+Shift+S | snip a region to the clipboard |
| PrtScn | screenshot toolbar |
| Ctrl+Shift+Esc | Activity Monitor (Task Manager) |
| Ctrl+Alt+Del | Force Quit |
| F11 | full screen |

### Finder (Explorer)
| Keys | Action |
|---|---|
| Enter | open |
| F2 | rename |
| Delete / Shift+Delete | to Trash / delete immediately (asks first) |
| Backspace, Alt+← / → | back / forward |
| Alt+↑ | parent folder |
| Ctrl+X then Ctrl+V | move files |
| Ctrl+Shift+N | new folder |
| Ctrl+E | search |
| Ctrl+L | type a path ("Go to folder") |
| Alt+Enter | properties (Get Info) |

### Browsers
Alt+← / → back and forward, Alt+D address bar, F5 / Ctrl+F5 reload, Ctrl+H history, Ctrl+Tab and Ctrl+1…9 tabs.

### Mouse
Wheel direction and smooth scrolling are handled by **Mos** (install it separately). Hammerspoon can reverse the wheel instead: set `reverseMouseWheel = true` in `config.lua`, but never use both. Ctrl+click adds to a selection (instead of right-click). Ctrl+wheel zooms. Pointer acceleration is off for mice.

## Remote Desktop and VMs

MacPort switches off while Windows App (Remote Desktop), Parallels, VMware, UTM, VirtualBox, Citrix or Horizon is in front, so Windows receives the real keys. To add an app, add its bundle ID in two places: `karabiner/generate.py` (`REMOTE`) and `hammerspoon/macport/config.lua` (`passthroughApps`). Find an app's ID with `osascript -e 'id of app "AppName"'`.

## Customising

* **Hammerspoon:** edit `hammerspoon/macport/*.lua`, then choose **Reload Config** from the Hammerspoon menu-bar icon.
* **Keys:** edit `karabiner/generate.py`, run `python3 karabiner/generate.py`, then `bash install.sh --no-apps --no-defaults`.
* **Turning off one rule:** Karabiner-Elements → Complex Modifications. Every MacPort rule is listed separately there.

## Known gaps

* **Home/End** work in native Mac apps, browsers, VS Code and JetBrains. A few apps that ignore macOS key bindings (for example Firefox in some fields) keep Mac behaviour.
* **VS Code terminal:** Ctrl+C becomes Cmd+C (copy). Use **right Ctrl+C** to interrupt, or add this to VS Code's `keybindings.json` so Ctrl+C interrupts when nothing is selected:
  ```json
  { "key": "cmd+c", "command": "workbench.action.terminal.sendSequence",
    "args": { "text": "\u0003" }, "when": "terminalFocus && !terminalTextSelected" }
  ```
* **Password fields:** macOS blocks all remapping in password fields (Secure Input), so remapped shortcuts don't work there.
* **Clipboard history** keeps text only, in memory, and skips items that password managers mark as secret.
* **Windows on other desktops:** Alt+F4 only counts windows on the current desktop when deciding whether to quit the app. Set `altF4QuitsLastWindow = false` if you use several desktops.
* **Company Macs:** IT policy (MDM) can block driver extensions or Accessibility permissions. If a permission switch is greyed out, that part won't work.
