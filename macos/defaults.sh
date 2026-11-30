#!/usr/bin/env bash
# MacPort: Windows-like macOS system settings. Safe to re-run.
# Some settings only take effect after you log out and back in.
set -euo pipefail

SHOW_HIDDEN_FILES="${SHOW_HIDDEN_FILES:-true}"   # SHOW_HIDDEN_FILES=false bash defaults.sh

say() { printf '   • %s\n' "$*"; }

echo "Keyboard"
say "fast key repeat, no accent popup when holding a key"
defaults write -g KeyRepeat -int 2
defaults write -g InitialKeyRepeat -int 25
defaults write -g ApplePressAndHoldEnabled -bool false
say "F1-F12 are real function keys (media keys need Fn)"
defaults write -g com.apple.keyboard.fnState -bool true
say "Tab moves through every control in dialogs"
defaults write -g AppleKeyboardUIMode -int 2
say "no autocorrect, auto-capitalise, smart quotes or smart dashes"
for key in NSAutomaticSpellingCorrectionEnabled NSAutomaticCapitalizationEnabled \
           NSAutomaticPeriodSubstitutionEnabled NSAutomaticQuoteSubstitutionEnabled \
           NSAutomaticDashSubstitutionEnabled WebAutomaticSpellingCorrectionEnabled; do
  defaults write -g "$key" -bool false
done

# System shortcuts. Modifier masks: Ctrl 262144, Opt 524288, Cmd 1048576, Fn 8388608.
set_hotkey() { # id enabled(true|false) char keycode modifiers
  defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add "$1" \
    "<dict><key>enabled</key><$2/><key>value</key><dict><key>parameters</key><array><integer>$3</integer><integer>$4</integer><integer>$5</integer></array><key>type</key><string>standard</string></dict></dict>"
}
say "switch keyboard language with Ctrl+Opt+Cmd+Space (Karabiner sends it for Win+Space and Alt+Shift)"
set_hotkey 60 true 32 49 1835008
say "Ctrl+Up / Ctrl+Down no longer open Mission Control (use Win+Tab)"
set_hotkey 32 false 65535 126 8650752
set_hotkey 33 false 65535 125 8650752

echo "Mouse and trackpad"
say "no pointer acceleration for mice"
defaults write -g com.apple.mouse.linear -bool true
say "tap to click"
defaults write com.apple.AppleMultitouchTrackpad Clicking -bool true
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad Clicking -bool true
defaults -currentHost write -g com.apple.mouse.tapBehavior -int 1
defaults write -g com.apple.mouse.tapBehavior -int 1
# Wheel direction: trackpad keeps natural scrolling; Hammerspoon reverses only the mouse wheel.

echo "Windows"
say "double-click a title bar to maximise"
defaults write -g AppleActionOnDoubleClick -string "Maximize"
say "always show scroll bars"
defaults write -g AppleShowScrollBars -string "Always"
say "clicking the wallpaper does not hide all windows; Stage Manager off; no gaps when tiling"
defaults write com.apple.WindowManager EnableStandardClickToShowDesktop -bool false
defaults write com.apple.WindowManager GloballyEnabled -bool false
defaults write com.apple.WindowManager EnableTiledWindowMargins -bool false
say "expanded Save and Print dialogs, save to disk rather than iCloud"
defaults write -g NSNavPanelExpandedStateForSaveMode -bool true
defaults write -g NSNavPanelExpandedStateForSaveMode2 -bool true
defaults write -g PMPrintingExpandedStateForPrint -bool true
defaults write -g PMPrintingExpandedStateForPrint2 -bool true
defaults write -g NSDocumentSaveNewDocumentsToCloud -bool false

echo "Finder"
say "show file extensions, hidden files=$SHOW_HIDDEN_FILES, path bar, status bar, full path in title"
defaults write -g AppleShowAllExtensions -bool true
defaults write com.apple.finder AppleShowAllFiles -bool "$SHOW_HIDDEN_FILES"
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder ShowStatusBar -bool true
defaults write com.apple.finder _FXShowPosixPathInTitle -bool true
defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false
say "folders on top, details (list) view, search in the current folder"
defaults write com.apple.finder _FXSortFoldersFirst -bool true
defaults write com.apple.finder _FXSortFoldersFirstOnDesktop -bool true
defaults write com.apple.finder FXPreferredViewStyle -string "Nlsv"
defaults write com.apple.finder FXDefaultSearchScope -string "SCcf"
say "new windows open your home folder; drives shown on the desktop"
defaults write com.apple.finder NewWindowTarget -string "PfHm"
defaults write com.apple.finder NewWindowTargetPath -string "file://${HOME}/"
defaults write com.apple.finder ShowExternalHardDrivesOnDesktop -bool true
defaults write com.apple.finder ShowRemovableMediaOnDesktop -bool true
say "no .DS_Store files on network shares and USB drives"
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true
defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true

echo "Dock"
say "minimised windows go into their app's icon (like the taskbar); dots under running apps"
defaults write com.apple.dock minimize-to-application -bool true
defaults write com.apple.dock show-process-indicators -bool true
defaults write com.apple.dock show-recents -bool false
say "desktops (Spaces) keep their order"
defaults write com.apple.dock mru-spaces -bool false
say "bottom-right hot corner off (was Quick Note)"
defaults write com.apple.dock wvous-br-corner -int 1
defaults write com.apple.dock wvous-br-modifier -int 0

echo "Screenshots"
say "saved to ~/Pictures/Screenshots as PNG, without window shadows"
mkdir -p "$HOME/Pictures/Screenshots"
defaults write com.apple.screencapture location -string "$HOME/Pictures/Screenshots"
defaults write com.apple.screencapture type -string "png"
defaults write com.apple.screencapture disable-shadow -bool true

# Apply
ACTIVATE=/System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings
[ -x "$ACTIVATE" ] && "$ACTIVATE" -u >/dev/null 2>&1 || true
killall Finder Dock SystemUIServer >/dev/null 2>&1 || true
