# RightClickMenuManager - Flutter application

Windows 11 context-menu manager UI, built with Flutter and a FlClash-inspired Material 3
card layout. Version **1.1.0** (build **110**).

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
- Collapsible sidebar with anchored icons and a sliding selected indicator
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

## Release artifacts

The GitHub release publishes:

- `RightClickMenuManager-1.1.0-x64.zip`
- `RightClickMenuManager-1.1.0-arm64.zip`

The app is portable. Extract the archive and run the application. The 1.1.0 build is unsigned;
SmartScreen may show an "unrecognized app" prompt.

## License

MIT. See the repository [`LICENSE`](../LICENSE).
