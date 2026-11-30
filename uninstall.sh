#!/usr/bin/env bash
# Removes MacPort's keyboard rules, key bindings and Hammerspoon config.
# Leaves the apps installed and system settings as they are (backups: ~/.macport-backup).
set -euo pipefail
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

KJSON="$HOME/.config/karabiner/karabiner.json"
if [ -f "$KJSON" ]; then
  osascript -l JavaScript "$REPO/karabiner/merge.js" "$KJSON" --remove
fi
rm -f "$HOME/.config/karabiner/assets/complex_modifications/macport.json"

KB="$HOME/Library/KeyBindings/DefaultKeyBinding.dict"
if [ -f "$KB" ] && cmp -s "$KB" "$REPO/macos/DefaultKeyBinding.dict"; then
  rm -f "$KB" && echo "removed $KB"
fi

HS="$HOME/.hammerspoon"
[ -L "$HS/macport" ] && rm "$HS/macport" && echo "removed $HS/macport"
if [ -f "$HS/init.lua" ]; then
  sed -i '' -e '/^-- MacPort (Windows-style behaviour)$/d' -e '/^require("macport")$/d' "$HS/init.lua"
fi
pgrep -x Hammerspoon >/dev/null && killall Hammerspoon || true

echo "MacPort removed. To remove the apps too:"
echo "  brew uninstall --cask karabiner-elements hammerspoon alt-tab"
