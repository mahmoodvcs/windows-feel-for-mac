# Windows feel for Mac

Makes macOS behave like Windows: keyboard shortcuts, window snapping, Alt+Tab by window, Explorer-style Finder, clipboard history, and the mouse wheel.

It is for people who use Windows most of the time, or who are moving to a Mac and don't want to relearn their muscle memory. Everything is free and open source, every part can be switched off on its own, and `uninstall.sh` removes it.

**Contents:** [How it works](#how-it-works) · [Requirements](#requirements) · [Install](#install) · [What gets installed](#what-gets-installed) · [Keyboard layout](#keyboard-layout) · [Cheat sheet](#cheat-sheet) · [Remote Desktop and VMs](#remote-desktop-and-vms) · [Customising](#customising) · [Suggested apps](#suggested-apps) · [Uninstall](#uninstall) · [Troubleshooting](#troubleshooting) · [Known gaps](#known-gaps) · [Project layout](#project-layout)

## How it works

This is a set of configuration files for three free apps, plus a script that changes some macOS settings:

| Part | What it does |
|---|---|
| **Karabiner-Elements** | Rewrites keys at the driver level: Ctrl→Cmd shortcuts, Win key, Home/End helpers, browser and Finder keys, MacBook modifier order |
| **Hammerspoon** | Runs Lua scripts for anything that needs logic: window snapping, Alt+F4, Win+E/D/L/M/V/1–9, Finder behaviour, clipboard history, mouse |
| **AltTab** | Alt+Tab through every window, including minimised ones, with previews |
| `macos/defaults.sh` | Finder, Dock, keyboard, trackpad, window and screenshot settings |
| `macos/DefaultKeyBinding.dict` | Home/End/PageUp/PageDown in native macOS text fields |

Most Win-key shortcuts are a two-step relay: Karabiner turns **Win+_key_** into **Ctrl+Opt+Cmd+_key_**, and Hammerspoon listens for that combination and does the work.

## Requirements

* macOS on Apple silicon or Intel.
* An administrator account, to approve the Karabiner driver and the Accessibility permissions.
* [Homebrew](https://brew.sh) to install the apps. If it's missing, the installer offers to install it. You can also install the three apps yourself and skip this.
* Python 3, only if you change the keyboard rules (see [Customising](#customising)). Running `python3` once makes macOS offer to install it.

## Install

1. Clone the repository to the Mac. The rest of this README assumes it is in `~/windows-feel-for-mac`:
   ```bash
   git clone https://github.com/mahmoodvcs/windows-feel-for-mac.git ~/windows-feel-for-mac
   ```
   You can also [download it as a ZIP](https://github.com/mahmoodvcs/windows-feel-for-mac/archive/refs/heads/main.zip) and unzip it there. **Keep the folder where it is.** Hammerspoon loads its config from it through a link, so moving or deleting the folder breaks it.
2. Run the installer:
   ```bash
   cd ~/windows-feel-for-mac
   bash install.sh
   ```
3. Grant the permissions the installer lists at the end (see [Permissions](#permissions)).
4. Log out and back in once, so that the key-repeat and keyboard settings take effect.

You can safely re-run the installer, for example after updating with `git pull` or after changing a setting.

| Option | Effect |
|---|---|
| `--no-apps` | Don't install apps with Homebrew (you installed them yourself) |
| `--no-defaults` | Don't change system settings; only install the key and window behaviour |
| `SHOW_HIDDEN_FILES=false bash install.sh` | Keep hidden files hidden in Finder (they are shown by default) |

## What gets installed

### Apps

Installed with `brew install --cask` if they are not already in `/Applications`:

| App | Homebrew cask | Starts at login |
|---|---|---|
| Karabiner-Elements | `karabiner-elements` | yes (its own background service) |
| Hammerspoon | `hammerspoon` | yes (the installer turns this on) |
| AltTab | `alt-tab` | set this in AltTab's settings |

### Files

| File | Change | Backed up first |
|---|---|---|
| `~/.config/karabiner/karabiner.json` | The rules are added to your **selected** Karabiner profile. Your other rules are kept. Rules from an earlier install are replaced. | yes |
| `~/.config/karabiner/assets/complex_modifications/windows-feel-for-mac.json` | Copy of the rules, so you can re-add them from the Karabiner UI | no (only used by this setup) |
| `~/Library/KeyBindings/DefaultKeyBinding.dict` | Home/End key bindings for native text fields | yes, if you had a different one |
| `~/.hammerspoon/windows-feel-for-mac` | Link to `hammerspoon/windows-feel-for-mac` in this folder | yes, if it was a real folder |
| `~/.hammerspoon/init.lua` | One line added: `require("windows-feel-for-mac")`. The rest of your config is untouched. | yes |

Backups go into a timestamped folder under `~/.windows-feel-for-mac-backup/`.

### System settings (`macos/defaults.sh`)

These are applied with `defaults write`. They are **not** backed up, and `uninstall.sh` does **not** undo them. Use `--no-defaults` if you don't want them, or see [Uninstall](#uninstall) to reverse them.

| Area | Changes |
|---|---|
| Keyboard | Fast key repeat; holding a key repeats it instead of showing the accent popup; F1–F12 are real function keys (media keys need Fn); Tab moves through every control in dialogs; autocorrect, auto-capitalisation, smart quotes and smart dashes turned off |
| Shortcuts | Ctrl+Opt+Cmd+Space switches the input language, which Karabiner uses for Win+Space and Alt+Shift. Ctrl+↑/↓ no longer open Mission Control |
| Mouse and trackpad | No pointer acceleration for mice; tap to click on the trackpad |
| Windows | Double-clicking a title bar maximises; scroll bars always visible; clicking the wallpaper doesn't hide windows; Stage Manager off; no gaps when tiling; Save and Print dialogs open expanded; new documents save to disk rather than iCloud |
| Finder | File extensions shown; hidden files shown; path bar, status bar and full path in the title; folders sorted first; list view by default; search looks in the current folder; new windows open your home folder; external drives on the desktop; no `.DS_Store` files on network and USB drives |
| Dock | Minimised windows go into their app's icon, like the taskbar; no recent-apps section; desktops (Spaces) keep their order; the bottom-right hot corner (Quick Note) is off |
| Screenshots | Saved as PNG to `~/Pictures/Screenshots`, without window shadows |

### Permissions

macOS asks for these the first time. The installer opens System Settings for you.

| App | Permission | Why |
|---|---|---|
| Karabiner-Elements | General → Login Items & Extensions → **Driver Extensions** | Its virtual keyboard |
| | Privacy & Security → **Input Monitoring**: `karabiner_grabber`, `karabiner_observer` | Reading key presses |
| | Keyboard Setup Assistant: choose **ANSI** (US) or **ISO** | Appears once for each new keyboard |
| Hammerspoon | Privacy & Security → **Accessibility** | Moving windows, sending keys |
| | Allow it to control **Finder** when asked | Win+E |
| AltTab | Privacy & Security → **Accessibility** and **Screen Recording** | Switching windows and showing previews |

In AltTab's settings, set "Show minimized windows" and "Show windows from all Spaces" to **Show** so it behaves like Windows.

## Keyboard layout

* **Windows keyboard:** use it as it is. Ctrl, Win and Alt do what they do on Windows.
* **MacBook keyboard:** the bottom-left keys are rearranged to match a Windows laptop:
  `fn control option command` → **Ctrl Fn Win Alt**. On the right side, `command option` → **Alt Ctrl**. The rearrangement only applies to the built-in keyboard, so an external Windows keyboard is not affected.
* **Left Ctrl** = Windows Ctrl. **Right Ctrl** = real Mac Ctrl, for when you need it (for example Ctrl+C in a terminal inside an editor).
* Tapping **Win** on its own opens Spotlight, like the Start menu.
* Do **not** change "Modifier Keys" in System Settings. Karabiner handles them, and changing both makes the keys swap twice.

## Cheat sheet

### Text
| Keys | Action |
|---|---|
| Ctrl+C / X / V / Z / Y / A / S / F / P / N / O / W / T … | as on Windows |
| Home / End, Shift+Home / End | start / end of line (select) |
| Ctrl+Home / End | start / end of document |
| PageUp / PageDown (+Shift) | page up / down (select) |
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
| Win+R, Win+S, Win+Q | Spotlight |
| Win+← / → / ↑ / ↓ | snap left / right, maximise, restore or minimise (quarters supported) |
| Win+Shift+← / → | move window to the other monitor |
| Win+D | show desktop |
| Win+M / Win+Shift+M | minimise all / restore |
| Win+Tab | Mission Control (Task View) |
| Win+Ctrl+← / → | previous / next desktop |
| Win+1 … 9 | open taskbar app N; press again to cycle its windows (see [Customising](#customising)) |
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
| Delete / Ctrl+D | to Trash |
| Shift+Delete | delete immediately (asks first) |
| Backspace, Alt+← / → | back / forward |
| Alt+↑ | parent folder |
| Ctrl+X then Ctrl+V | move files |
| Ctrl+Shift+N | new folder |
| Ctrl+E | search |
| Ctrl+L | type a path ("Go to folder") |
| Alt+Enter | properties (Get Info) |

Enter, F2, Delete and Backspace only act on files while the file list has focus, so they still work normally while you type a file name.

### Browsers
Alt+← / → back and forward, Alt+D address bar, F5 / Ctrl+F5 reload, Ctrl+H history, Ctrl+Tab and Ctrl+1…9 tabs. Works in Chrome, Safari, Firefox, Edge, Brave, Arc, Vivaldi and Opera.

### Mouse
| Action | Result |
|---|---|
| Wheel | scrolls the Windows way with **Mos** installed (see [Suggested apps](#suggested-apps)); the trackpad keeps Mac scrolling |
| Ctrl+click | adds to a selection (on a Mac it normally right-clicks) |
| Ctrl+wheel | zoom |
| Pointer speed | no acceleration for mice |

## Remote Desktop and VMs

Everything switches off while Windows App (Remote Desktop), Parallels, VMware Fusion, VMware/Omnissa Horizon, UTM, VirtualBox or Citrix is in front, so Windows receives the real keys. It switches back on when you leave the app.

To add an app, add its bundle ID in two places, then reinstall the rules (see [Changing keys](#changing-keys)):

* `REMOTE` in `karabiner/generate.py` (a regular expression, for example `r"^com\.example\.App$"`)
* `passthroughApps` in `hammerspoon/windows-feel-for-mac/config.lua` (the exact ID)

To find an app's ID, run `osascript -e 'id of app "AppName"'`.

## Customising

### Hammerspoon settings

Most choices are in [`hammerspoon/windows-feel-for-mac/config.lua`](hammerspoon/windows-feel-for-mac/config.lua). After editing it, choose **Reload Config** from the Hammerspoon menu-bar icon. You don't need to re-run the installer.

| Setting | Default | What it does |
|---|---|---|
| `taskbar` | Finder, Chrome, Outlook, Teams, VS Code | Apps for Win+1 … Win+9, in order, like pinned taskbar icons. Use the name as shown in `/Applications` |
| `explorerFolder` | your home folder | Folder that Win+E opens |
| `reverseMouseWheel` | `false` | Hammerspoon reverses the mouse wheel. Leave it off if you use Mos: running both makes them cancel out |
| `ctrlClickLikeWindows` | `true` | Ctrl+click adds to a selection and Ctrl+wheel zooms. Set to `false` to keep Ctrl+click as right-click |
| `altF4QuitsLastWindow` | `true` | Alt+F4 on an app's last window also quits the app |
| `clipboardHistorySize` | `60` | Number of items Win+V remembers |
| `passthroughApps` | VMs and remote desktops | Apps where everything switches off |

### Changing Hammerspoon behaviour

Each feature is a separate module in `hammerspoon/windows-feel-for-mac/`: `windows.lua`, `shortcuts.lua`, `finder.lua`, `clipboard.lua` and `mouse.lua`. Edit them, then reload the config. To add a Win+_key_ shortcut:

1. Add the key to the list in the "Windows-key shortcuts" section of `karabiner/generate.py`, so that Win+_key_ is sent on as Ctrl+Opt+Cmd+_key_.
2. Bind it in a Hammerspoon module, for example in `shortcuts.lua`:
   ```lua
   util.hotkey(W, "n", function() hs.application.launchOrFocus("Notes") end)
   ```
3. Regenerate the Karabiner rules (below) and reload the Hammerspoon config.

If a module fails to start, Hammerspoon shows an alert and writes the error to its console (menu-bar icon → Console).

### Changing keys

The Karabiner rules are generated by [`karabiner/generate.py`](karabiner/generate.py). Don't edit `rules.json` by hand, because the next generation overwrites it.

```bash
python3 karabiner/generate.py
bash install.sh --no-apps --no-defaults
```

The lists at the top of `generate.py` decide where app-specific keys apply. Add an app's bundle ID to the right list:

| List | Used for |
|---|---|
| `TERMINALS` | Ctrl keys pass through unchanged; Ctrl+Shift+C/V copy and paste |
| `BROWSERS` | Alt+←/→, Alt+D, F5, Ctrl+H |
| `CODE_EDITORS` | Ctrl+G keeps the editor's "go to line" |
| `REMOTE` | Everything off (VMs and remote desktops) |

### Turning off one rule

Open Karabiner-Elements → **Complex Modifications**. Every rule is listed separately there, with a name starting with "Windows feel:". Remove the ones you don't want. Re-running the installer adds them back, so to remove a rule for good, delete it from `generate.py` instead.

### System settings

Edit or comment out lines in [`macos/defaults.sh`](macos/defaults.sh), then run `bash macos/defaults.sh`. You can also change any of these settings in System Settings afterwards. They are only applied when you run the installer.

## Suggested apps

`install.sh` installs only Karabiner-Elements, Hammerspoon and AltTab. The apps below are optional. [APPS.md](APPS.md) has the full list, with install commands.

| App | Windows equivalent | Why |
|---|---|---|
| **Mos** (recommended) | Normal mouse wheel | Windows wheel direction and smooth scrolling for the mouse, without changing the trackpad. `brew install --cask mos` |
| **Ice** | System tray hidden icons | The MacBook notch hides menu-bar icons when there are too many |
| **BetterDisplay** | Display scaling | Fixes blurry text on 1080p and 1440p external monitors |
| **MonitorControl** | Monitor brightness keys | Brightness and volume keys for external monitors |
| **Keka** / **The Unarchiver** | 7-Zip | Opens .7z and .rar files |
| **AppCleaner** | Add/Remove Programs | Removes an app and its leftover files |
| **Raycast** | PowerToys Run | A better launcher for the Win key: set its hotkey to Cmd+Space |

**Don't install** other window snappers (Rectangle, Magnet, Moom), clipboard managers (Maccy, Paste), wheel reversers (Scroll Reverser, LinearMouse) or another Alt+Tab app. This setup already does their job, and two tools grabbing the same keys fight each other.

## Uninstall

```bash
cd ~/windows-feel-for-mac
bash uninstall.sh
```

This removes the rules from Karabiner (your other rules stay), the `DefaultKeyBinding.dict` (only if it is still the one this setup installed), the Hammerspoon link and the `require("windows-feel-for-mac")` line. It leaves the following alone:

* **The apps.** Remove them with `brew uninstall --cask karabiner-elements hammerspoon alt-tab`.
* **System settings.** Change them back in System Settings, or reset one with `defaults delete`, for example `defaults delete com.apple.finder AppleShowAllFiles`, then `killall Finder`. The full list is in `macos/defaults.sh`.
* **Backups** in `~/.windows-feel-for-mac-backup/`. Copy a file back from there if you want your previous Karabiner or Hammerspoon config.

## Troubleshooting

| Problem | Fix |
|---|---|
| No keys are remapped | Check that the Karabiner driver extension and Input Monitoring are allowed, then open Karabiner-Elements and check that the "Windows feel:" rules are listed under Complex Modifications |
| Win+arrows, Win+E, Win+V do nothing | Hammerspoon needs Accessibility permission. Then choose Reload Config from its menu-bar icon. "Windows feel loaded" should appear |
| Ctrl and Cmd seem swapped twice | Reset System Settings → Keyboard → Keyboard Shortcuts → **Modifier Keys** to the defaults |
| Home/End don't work in an app | Quit and reopen the app; it reads key bindings at launch |
| Alt+Tab shows apps, not windows | AltTab needs Accessibility and Screen Recording permission. Check its settings as described in [Permissions](#permissions) |
| Mouse wheel goes the wrong way | Use either Mos or `reverseMouseWheel`, not both |
| Keys stop working in a VM or remote desktop | That's intentional. If they stop working in another app, check that it isn't in `REMOTE` / `passthroughApps` |
| Hammerspoon config errors after moving the folder | Re-run `bash install.sh --no-apps --no-defaults` from the new location |

## Known gaps

* **Home/End** work in native Mac apps, browsers, VS Code and JetBrains. A few apps that ignore macOS key bindings (for example Firefox in some fields) keep Mac behaviour.
* **VS Code terminal:** Ctrl+C becomes Cmd+C (copy). Use **right Ctrl+C** to interrupt, or add this to VS Code's `keybindings.json` so Ctrl+C interrupts when nothing is selected:
  ```json
  { "key": "cmd+c", "command": "workbench.action.terminal.sendSequence",
    "args": { "text": "\u0003" }, "when": "terminalFocus && !terminalTextSelected" }
  ```
* **Password fields:** macOS blocks all remapping in password fields (Secure Input), so remapped shortcuts don't work there.
* **Clipboard history** keeps text only, in memory. It is cleared when Hammerspoon quits, and it skips items that password managers mark as secret.
* **Windows on other desktops:** Alt+F4 only counts windows on the current desktop when deciding whether to quit the app. Set `altF4QuitsLastWindow = false` if you use several desktops.
* **Mouse side buttons:** back/forward buttons only work in some apps (Chrome yes, Finder no).
* **Company Macs:** IT policy (MDM) can block driver extensions or Accessibility permissions. If a permission switch is greyed out, that part won't work; ask IT to allow it.

## Project layout

```text
install.sh                    installer (safe to re-run)
uninstall.sh                  removes the rules and config
APPS.md                       suggested apps, and ones to avoid
macos/
  defaults.sh                 system settings
  DefaultKeyBinding.dict      Home/End in native text fields
karabiner/
  generate.py                 source of the keyboard rules (edit this)
  rules.json                  generated rules (don't edit)
  merge.js                    adds or removes the rules in karabiner.json
hammerspoon/windows-feel-for-mac/
  config.lua                  your settings
  init.lua                    loads the modules, pauses them in VMs
  windows.lua                 snapping, Alt+F4, Win+D/M/Tab, Win+1–9
  shortcuts.lua               Win+E, Win+L, Win+I
  finder.lua                  Explorer-style keys in Finder
  clipboard.lua               Win+V clipboard history
  mouse.lua                   wheel direction, Ctrl+click, Ctrl+wheel
  util.lua                    shared helpers
```
