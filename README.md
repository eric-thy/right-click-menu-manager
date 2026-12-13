# RightClickMenuManager

A reversible Windows 11 context-menu manager with a Flutter UI.

The app inventories the Explorer context menu from registry and Appx sources, then lets you
enable or disable each entry with a reversible switch. Version **1.2.0** is available now.

[Download for Windows x64](https://github.com/eric-thy/right-click-menu-manager/releases/download/v1.2.0/RightClickMenuManager-1.2.0-x64-Setup.exe) ·
[Download for Windows ARM64](https://github.com/eric-thy/right-click-menu-manager/releases/download/v1.2.0/RightClickMenuManager-1.2.0-arm64-Setup.exe) ·
[Release notes](https://github.com/eric-thy/right-click-menu-manager/releases/tag/v1.2.0)

![RightClickMenuManager 1.2.0](docs/screenshot-1.2.0.png)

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

Run the Setup executable for your processor. Choose an installation folder and optionally
add a desktop shortcut. The Start menu entry opens the installed app. Setup and the app
request administrator access through Windows UAC. Use a protected folder such as the
default Program Files location.

Close the previous portable version before installation. Use the same Windows account
to access existing history. If Windows prompts for a different administrator account,
the app operates on that account's profile.

Remove the app from **Settings → Apps → Installed apps**. Uninstalling preserves your
settings, journal, backups and menu changes. To reverse changes, use **Restore all**
before uninstalling.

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

To create Setup, install Inno Setup 6.7 and use PowerShell 7 from the repository root.
The packaging script checks the version, architecture and UAC manifest and downloads
a pinned Simplified Chinese translation from the Inno Setup project.

```powershell
./installer/build.ps1 -Arch x64
```

Use a native Windows ARM64 host for the ARM64 build. GitHub Actions tests both
installers in a custom folder, including upgrade and removal. Only version tags can
publish release assets.

## Architecture

- `flutter_app/` contains the Flutter UI and the app state/update logic.
- `flutter_app/assets/backend/cmm_helper.exe` is a headless C# helper compiled from
  `flutter_app/backend/` that performs registry/Appx scanning, COM title resolution, and
  reversible changes. It is installed next to the app and called through JSON files.
- The installed app always uses the helper next to the runner.

## Code signing

Version 1.2.0 is **unsigned**. Windows may display SmartScreen and unknown-publisher
warnings. Compare the download with the SHA-256 digest on the release page. See the
[code signing policy](CODE_SIGNING_POLICY.md).

## Privacy and security

- No telemetry is collected.
- Update checks contact the GitHub Releases API only when enabled.
- Privacy policy: [`PRIVACY.md`](PRIVACY.md)
- Security policy: [`SECURITY.md`](SECURITY.md)

## License

MIT. See [`LICENSE`](LICENSE).
