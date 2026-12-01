# Recommended apps

`install.sh` already installs Karabiner-Elements, Hammerspoon and AltTab. This page lists other apps that make a Mac easier for a Windows user. They are all optional: install them by hand, or with the `brew` command shown. If a name is not found, run `brew search <name>` to look it up.

## Installed separately

| App | Windows equivalent | Why |
|---|---|---|
| **Mos** | Normal mouse wheel | Smooth scrolling and Windows wheel direction for the mouse; the trackpad stays as it is. The Hammerspoon wheel reversal is off (`reverseMouseWheel = false` in `hammerspoon/windows-feel-for-mac/config.lua`), because running both makes them cancel out. `brew install --cask mos` |

## Likely to help

| App | Windows equivalent | Why | Install |
|---|---|---|---|
| **Ice** (free) | System tray "hidden icons" | On a MacBook Pro the notch in the screen hides menu bar icons when there are too many. Ice lets you hide and reveal them. | `brew install --cask jordanbaird-ice` |
| **BetterDisplay** (free tier) | Display scaling | Text looks blurry on normal 1080p/1440p external monitors on a Mac. This fixes the scaling. | `brew install --cask betterdisplay` |
| **MonitorControl** (free) | Monitor brightness keys | Lets the keyboard control an external monitor's brightness and volume. | `brew install --cask monitorcontrol` |
| **Keka** or **The Unarchiver** (free) | 7-Zip | macOS can't open .7z or .rar files on its own. | `brew install --cask keka` or `brew install --cask the-unarchiver` |
| **AppCleaner** (free) | Add/Remove Programs | Uninstalls an app along with the leftover files it scatters around. | `brew install --cask appcleaner` |

## Optional, depending on how you work

| App | Windows equivalent | When | Install |
|---|---|---|---|
| **Raycast** | PowerToys Run | A better Win-key launcher than Spotlight: calculator, unit conversion, quick commands. Set its hotkey to Cmd+Space; the Win key sends Cmd+Space, so the Win key then opens Raycast. | `brew install --cask raycast` |
| **Shottr** | ShareX / Snipping Tool | Screenshots with annotation and blur. The built-in screenshot tool can't edit. | `brew install --cask shottr` |
| **IINA** or **VLC** | VLC / MPC | The built-in player is limited. | `brew install --cask iina` or `brew install --cask vlc` |
| **Stats** | Task Manager's Performance tab | CPU, memory and network in the menu bar. | `brew install --cask stats` |
| **Windows App** | Remote Desktop | If you connect to Windows machines. Keys are already passed through to it unchanged. | `brew install --cask windows-app` |
| **ForkLift** or **Commander One** | Total Commander | Only if you used a two-pane file manager. Finder already behaves like Explorer. | `brew install --cask forklift` or `brew install --cask commander-one` |

## Don't install these

This setup already does their job, and two tools grabbing the same keys will fight:

- Rectangle, Magnet or Moom (window snapping): Hammerspoon does Win+arrows
- Maccy or Paste (clipboard history): Hammerspoon does Win+V
- Scroll Reverser or LinearMouse (wheel direction): Mos does it
- Another Alt+Tab app: AltTab does it

## Already built into macOS

| Feature | Windows / PowerToys equivalent |
|---|---|
| Select a file in Finder and press Space | Peek (Quick Look preview) |
| Live Text: select text in any image or screenshot | Text Extractor |
| Digital Color Meter app (in Applications/Utilities) | Color Picker |

## Before you install

- **Company Mac:** install only what you'll actually use. Several of these need Accessibility or Screen Recording permission, and IT policy (MDM) may block them.
- **Mouse side buttons:** back/forward side buttons only work in some Mac apps (Chrome yes, Finder no). This could be added to Hammerspoon so they work everywhere.
