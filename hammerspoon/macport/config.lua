-- MacPort settings. Edit, then choose "Reload Config" from the Hammerspoon menu-bar icon.
return {
  -- Win+1 .. Win+9 open these apps, like pinned taskbar icons. Pressing again cycles
  -- through that app's windows. Use the app's name as shown in /Applications.
  taskbar = {
    "Finder",
    "Google Chrome",
    "Microsoft Outlook",
    "Microsoft Teams",
    "Visual Studio Code",
  },

  -- Folder that Win+E opens.
  explorerFolder = os.getenv("HOME"),

  -- Mouse wheel scrolls like Windows; the trackpad keeps macOS "natural" scrolling.
  -- Off because Mos does this (both on = they cancel out). Turn on if you remove Mos.
  reverseMouseWheel = false,

  -- Ctrl+click = Cmd+click (multi-select), Ctrl+scroll = zoom, like Windows.
  ctrlClickLikeWindows = true,

  -- Alt+F4 on an app's last window also quits the app, like Windows.
  altF4QuitsLastWindow = true,

  -- Win+V clipboard history (text only, kept in memory, passwords are skipped).
  clipboardHistorySize = 60,

  -- MacPort switches itself off while these apps are in front, so Windows in a
  -- VM / remote desktop gets the real keys. Keep in sync with REMOTE in karabiner/generate.py.
  passthroughApps = {
    "com.microsoft.rdc.macos",
    "com.microsoft.rdc.mac",
    "com.vmware.fusion",
    "com.vmware.horizon",
    "com.omnissa.horizon.client.mac",
    "com.parallels.desktop.console",
    "com.utmapp.UTM",
    "org.virtualbox.app.VirtualBoxVM",
    "com.citrix.receiver.icaviewer.mac",
  },
}
