# Privacy policy

RightClickMenuManager is a local Windows desktop utility.

## Data collection

- The application does not collect telemetry, analytics, crash reports, or usage data.
- Update checks contact the GitHub Releases API and include the app version. Automatic checks are enabled by default and can be disabled on the About page.
- It has no account system and does not ask for personal information.

## Local data

The application reads local registry keys, installed Appx package manifests, the SendTo directories,
and file metadata. When the user changes a menu item, it writes a local journal so the change can be
undone. These files are stored under:

```
%LOCALAPPDATA%\RightClickMenuManager\
```

App preferences are stored separately in `%LOCALAPPDATA%\RightClickMenuManagerData\settings.json`. Uninstalling preserves both folders. The history directory contains the change history (`history.xml`), optional registry backups, and
shortcuts moved out of the SendTo directory. It is never uploaded. The user can delete it after using
**Restore all**.

## System modifications

Setup writes application files, shortcuts and uninstall information. Menu changes are made only on user request. The app
writes reversible registry values and local files; see the project README for the exact mechanisms.
It does not install services, drivers, scheduled tasks, or startup entries.

## Third-party components

The application is built against the .NET Framework and Windows APIs that are part of Windows. It
does not bundle third-party libraries that collect data.

## Contact

Open an issue in this repository for privacy questions.

_Last updated: 2026-12-13._
