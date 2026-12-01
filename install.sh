#!/usr/bin/env bash
# Windows feel for Mac installer: makes macOS behave like Windows. Safe to re-run.
#   bash install.sh               everything
#   bash install.sh --no-apps     don't install apps with Homebrew (you installed them yourself)
#   bash install.sh --no-defaults skip system settings
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP="$HOME/.windows-feel-for-mac-backup/$(date +%Y%m%d-%H%M%S)"
INSTALL_APPS=1
APPLY_DEFAULTS=1
for arg in "$@"; do
  case "$arg" in
    --no-apps) INSTALL_APPS=0 ;;
    --no-defaults) APPLY_DEFAULTS=0 ;;
    *) echo "Unknown option: $arg"; exit 1 ;;
  esac
done

step() { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
warn() { printf '\033[1;33m!! %s\033[0m\n' "$*"; }
backup() { # copy a file/dir/link into the backup folder before we change it
  if [ -e "$1" ] || [ -L "$1" ]; then
    mkdir -p "$BACKUP"
    cp -RP "$1" "$BACKUP/" && echo "   backed up $1 -> $BACKUP/"
  fi
}

[ "$(uname)" = "Darwin" ] || { echo "Run this on the Mac."; exit 1; }

# ------------------------------------------------------------------- apps
APPS=( "karabiner-elements:Karabiner-Elements" "hammerspoon:Hammerspoon" "alt-tab:AltTab" )
app_installed() { [ -d "/Applications/$1.app" ] || [ -d "$HOME/Applications/$1.app" ]; }

if [ "$INSTALL_APPS" = 1 ]; then
  step "Apps: Karabiner-Elements (keys), Hammerspoon (windows, Finder, clipboard), AltTab (Alt+Tab)"
  missing=()
  for entry in "${APPS[@]}"; do app_installed "${entry#*:}" || missing+=("${entry%%:*}"); done
  if [ ${#missing[@]} -eq 0 ]; then
    echo "   all installed"
  else
    if ! command -v brew >/dev/null 2>&1; then
      for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do [ -x "$b" ] && eval "$("$b" shellenv)"; done
    fi
    if ! command -v brew >/dev/null 2>&1; then
      read -r -p "   Homebrew is needed to install ${missing[*]}. Install Homebrew now? [y/N] " ans
      if [[ "$ans" =~ ^[Yy] ]]; then
        /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
        for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do [ -x "$b" ] && eval "$("$b" shellenv)"; done
      else
        warn "Skipping apps. Install them yourself, then run: bash install.sh --no-apps"
        missing=()
      fi
    fi
    for cask in ${missing[@]+"${missing[@]}"}; do brew install --cask "$cask"; done
  fi
fi

# --------------------------------------------------------- system settings
if [ "$APPLY_DEFAULTS" = 1 ]; then
  step "System settings"
  bash "$REPO/macos/defaults.sh"
fi

# ------------------------------------------------------ Home/End key bindings
step "Home/End/PageUp/PageDown in text fields"
mkdir -p "$HOME/Library/KeyBindings"
KB="$HOME/Library/KeyBindings/DefaultKeyBinding.dict"
if [ -f "$KB" ] && ! cmp -s "$KB" "$REPO/macos/DefaultKeyBinding.dict"; then backup "$KB"; fi
cp "$REPO/macos/DefaultKeyBinding.dict" "$KB"
echo "   installed $KB (apps pick it up when restarted)"

# ----------------------------------------------------------------- Karabiner
step "Karabiner-Elements rules"
KDIR="$HOME/.config/karabiner"
mkdir -p "$KDIR/assets/complex_modifications"
backup "$KDIR/karabiner.json"
rm -f "$KDIR/assets/complex_modifications/macport.json" # name before the rename
cp "$REPO/karabiner/rules.json" "$KDIR/assets/complex_modifications/windows-feel-for-mac.json"
osascript -l JavaScript "$REPO/karabiner/merge.js" "$KDIR/karabiner.json" "$REPO/karabiner/rules.json"

# --------------------------------------------------------------- Hammerspoon
step "Hammerspoon config"
HS="$HOME/.hammerspoon"
mkdir -p "$HS"
MOD="windows-feel-for-mac"
# Remove the config from before the rename, when it was called "macport".
[ -L "$HS/macport" ] && rm "$HS/macport"
if grep -qs '^require("macport")$' "$HS/init.lua"; then
  backup "$HS/init.lua"
  sed -i '' -e '/^-- MacPort (Windows-style behaviour)$/d' -e '/^require("macport")$/d' "$HS/init.lua"
fi
if [ -e "$HS/$MOD" ] && [ ! -L "$HS/$MOD" ]; then backup "$HS/$MOD"; rm -rf "$HS/$MOD"; fi
ln -sfn "$REPO/hammerspoon/$MOD" "$HS/$MOD"
echo "   linked $HS/$MOD -> $REPO/hammerspoon/$MOD (keep this folder where it is)"
if ! grep -qs "require(\"$MOD\")" "$HS/init.lua"; then
  backup "$HS/init.lua"
  printf '\n-- Windows feel for Mac (Windows-style behaviour)\nrequire("%s")\n' "$MOD" >> "$HS/init.lua"
  echo "   added require(\"$MOD\") to $HS/init.lua"
fi

# ------------------------------------------------------------------- start
step "Starting apps"
pgrep -x Hammerspoon >/dev/null && killall Hammerspoon && sleep 1
for name in Karabiner-Elements Hammerspoon AltTab; do
  if app_installed "$name"; then open -a "$name"; else warn "$name is not installed"; fi
done

cat <<'EOF'

==> Almost done. macOS asks for permissions the first time. Please allow:

  1. Karabiner-Elements
       - System Settings > General > Login Items & Extensions > Driver Extensions: turn on Karabiner
       - System Settings > Privacy & Security > Input Monitoring: karabiner_grabber, karabiner_observer
       - When "Keyboard Setup Assistant" appears for your Windows keyboard: pick ANSI (US) or ISO
  2. Hammerspoon
       - Privacy & Security > Accessibility: Hammerspoon
       - Allow it to control Finder when asked (used by Win+E)
       - Then Hammerspoon menu-bar icon > Reload Config
  3. AltTab
       - Privacy & Security > Accessibility and Screen Recording (for window previews)
       - AltTab settings: "Show minimized windows" and "Show windows from all Spaces" = Show

  Do NOT change "Modifier Keys" in System Settings > Keyboard; Karabiner handles them.
  Log out and back in once so key-repeat settings apply.

  On a company Mac, IT (MDM) may block some of these permissions. If a switch is
  greyed out, that part will not work; ask IT to allow it.
EOF
open "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility" || true
