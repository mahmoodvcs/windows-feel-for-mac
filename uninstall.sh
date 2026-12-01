#!/usr/bin/env bash
# Removes the Windows feel for Mac keyboard rules, key bindings and Hammerspoon config.
# Leaves the apps installed and system settings as they are (backups: ~/.windows-feel-for-mac-backup).
# Also removes the config from before the rename, when it was called "macport".
set -euo pipefail
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

KJSON="$HOME/.config/karabiner/karabiner.json"
if [ -f "$KJSON" ]; then
  osascript -l JavaScript "$REPO/karabiner/merge.js" "$KJSON" --remove
fi
rm -f "$HOME/.config/karabiner/assets/complex_modifications/windows-feel-for-mac.json" \
      "$HOME/.config/karabiner/assets/complex_modifications/macport.json"

KB="$HOME/Library/KeyBindings/DefaultKeyBinding.dict"
if [ -f "$KB" ] && cmp -s "$KB" "$REPO/macos/DefaultKeyBinding.dict"; then
  rm -f "$KB" && echo "removed $KB"
fi

HS="$HOME/.hammerspoon"
for mod in windows-feel-for-mac macport; do
  if [ -L "$HS/$mod" ]; then rm "$HS/$mod" && echo "removed $HS/$mod"; fi
done
if [ -f "$HS/init.lua" ]; then
  sed -i '' -e '/^-- Windows feel for Mac (Windows-style behaviour)$/d' -e '/^require("windows-feel-for-mac")$/d' \
            -e '/^-- MacPort (Windows-style behaviour)$/d' -e '/^require("macport")$/d' "$HS/init.lua"
fi
pgrep -x Hammerspoon >/dev/null && killall Hammerspoon || true

echo "Windows feel for Mac removed. To remove the apps too:"
echo "  brew uninstall --cask karabiner-elements hammerspoon alt-tab"
