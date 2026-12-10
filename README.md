# RightClickMenuManager

A reversible Windows 11 context-menu manager with a Flutter UI.

The app inventories the Explorer context menu from registry and Appx sources, then lets you
enable or disable each entry with a reversible switch. Version **1.1.0** is available now.

[Download for Windows x64](https://github.com/eric-thy/right-click-menu-manager/releases/download/v1.1.0/RightClickMenuManager-1.1.0-x64.zip) ·
[Download for Windows ARM64](https://github.com/eric-thy/right-click-menu-manager/releases/download/v1.1.0/RightClickMenuManager-1.1.0-arm64.zip) ·
[Release notes](https://github.com/eric-thy/right-click-menu-manager/releases/tag/v1.1.0)

![RightClickMenuManager 1.1.0](docs/screenshot-1.1.0.png)

## Highlights

- FlClash-inspired frameless window with a collapsible sidebar and sliding accent indicator
- Unified custom dropdowns, press animations, and page transitions
- Searchable file-type picker with a fixed-height, scrollable panel
- Theme: follow system / light / dark, with color presets and an HSV palette picker
- Font selection and text scaling from 85% to 130%
- Language: follow system / Simplified Chinese / English
- About page with version, license, update checks, auto-check option, and update channel
- Dashboard, category views, search, filters, details, and custom context-menu items
- Native Windows ARM64 build; the bundled scanner helper is an x64-compatible component

## Install

Download the archive for your architecture and extract it. The app is portable and does not
require installation.

- **Windows x64**: `RightClickMenuManager-1.1.0-x64.zip`
- **Windows ARM64**: `RightClickMenuManager-1.1.0-arm64.zip`

System-level context-menu items require administrator rights. Every change made by the app is
journaled and can be undone.

## How disabling works

| Source | Reversible mechanism |
| --- | --- |
| Classic verb | Adds the `LegacyDisable` string value to the verb key |
| Modern command / shell extension | Adds the CLSID to the per-user `Shell Extensions\Blocked` key |
| New menu entry | Renames `ShellNew` to `ShellNew.__cmm_disabled` |
| Send To item | Moves the shortcut into the application backup directory |
| Custom entry | Creates a user-scoped key; can be deleted with a registry backup |

No software is uninstalled and no original command is deleted.

## Building

Requires Flutter `3.50.2` stable and the Visual Studio "Desktop development with C++" workload.

```powershell
cd flutter_app
flutter pub get
flutter build windows --release
```

Outputs:

```text
build\windows\x64\runner\Release\right_click_menu_manager.exe
build\windows\arm64\runner\Release\right_click_menu_manager.exe
```

The ARM64 build must be produced on a native Windows ARM64 host. The
`.github/workflows/flutter.yml` workflow builds both architectures on GitHub Actions.

## Architecture

- `flutter_app/` contains the Flutter UI and the app state/update logic.
- `flutter_app/assets/backend/cmm_helper.exe` is a headless C# helper compiled from
  `flutter_app/backend/` that performs registry/Appx scanning, COM title resolution, and
  reversible changes. It is installed next to the app and called through JSON files.
- The original C#/WPF implementation is retained in the repository history and in the
  repository history; `flutter_app/backend/` contains the shared scanning and management logic.

## Code signing

Version 1.1.0 is an **unsigned** build. Windows SmartScreen may show an "unrecognized app"
prompt. The SignPath Foundation free code-signing application is still being prepared.

Free code signing is provided by [SignPath.io](https://signpath.io), certificate by
[SignPath Foundation](https://signpath.org). The full policy is in
[`CODE_SIGNING_POLICY.md`](CODE_SIGNING_POLICY.md).

## Privacy and security

- No telemetry is collected.
- Update checks contact the GitHub Releases API only when enabled.
- Privacy policy: [`PRIVACY.md`](PRIVACY.md)
- Security policy: [`SECURITY.md`](SECURITY.md)

## License

MIT. See [`LICENSE`](LICENSE).
