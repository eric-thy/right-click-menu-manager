# RightClickMenuManager - Flutter application

Windows 11 context-menu manager UI, built with Flutter and a FlClash-inspired Material 3
card layout. Version **1.1.4** (build **114**).

This directory contains the application source, Flutter assets, and the headless C# helper
sources. The public release is described in the repository
[README](../README.md).

## Features

- Dashboard, categories, search, and all/enabled/disabled filters
- Files, folders, folder backgrounds, drives, desktop, and file-type views
- Windows 11 modern menu, classic commands, shell extensions, new menu, Send To, custom items
- Reversible toggles: undo one change or restore all changes
- Searchable file-type picker with a fixed-height scrollable panel
- Appearance: system/light/dark theme, accent presets, HSV palette picker, font, text scaling
- Language: follow system, Simplified Chinese, or English
- Collapsible sidebar with centered icons and an animated panel toggle
- About page: version, MIT, GitHub Releases update checks, update channel

## Build

Requires Flutter `3.50.2` stable and Visual Studio's "Desktop development with C++" workload.

```powershell
cd flutter_app
flutter pub get
flutter build windows --release
```

- x64: `build\windows\x64\runner\Release\right_click_menu_manager.exe`
- ARM64: build on a native Windows ARM64 host at
  `build\windows\arm64\runner\Release\right_click_menu_manager.exe`

The helper at `assets/backend/cmm_helper.exe` is rebuilt from `backend/` with:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\backend\build_helper.ps1
```

CMake copies it next to the main executable.

## Windows Setup

See the [repository build instructions](../README.md#building). Distribution uses separate Windows x64 and ARM64 installers. Both the installer and installed application request administrator privileges.

## License

MIT. See the repository [`LICENSE`](../LICENSE).
