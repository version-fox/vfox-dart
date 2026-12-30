# Using SDKs that are already on the machine

[中文](zh-CN/link.md) | [English](link.md)

If a Dart SDK is already on the machine — unpacked by hand, bundled with Flutter, or installed by another tool such as Scoop, Homebrew, a system package manager, asdf or mise — `vfox link --detect dart` adopts it instead of downloading another copy. `vfox link`, with `--detect` or [by hand](#linking-by-hand), needs vfox 1.1.0 or later (`vfox --version`); an older vfox has no such command and never loads the hook.

```bash
vfox link --detect dart
```

vfox lists what the plugin found and links what you pick. To link everything without being asked:

```bash
vfox link --detect -y dart
```

Afterwards `vfox use dart@...` works as usual, and `vfox list dart` marks linked versions with `(linked → <path>)`. Detection itself only reads files: it never executes anything inside an SDK.

## What it finds

A Dart SDK home needs a `version` file with a linkable version and a `dart` executable in `bin` (`dart.exe`, `dart.bat` or `dart.cmd` on Windows). A directory with `bin/flutter` or `bin/flutter.bat` is a Flutter root. The hook skips that root and checks the bundled SDK separately. It also recognises nested `dart-sdk` and `libexec` layouts, which is how asdf/mise entries and Homebrew kegs are covered. It looks in:

- The `DART_SDK` and `DART_HOME` environment variables. If either points to a Flutter root, the hook checks its `bin/cache/dart-sdk`.
- Flutter's bundled SDK (`FLUTTER_HOME/bin/cache/dart-sdk`), plus Flutter roots found on `PATH` (`.../bin/cache/dart-sdk`).
- Every `PATH` entry: a trailing `.../bin` is stripped to check the SDK home, and a Flutter `.../bin/cache/dart-sdk` there is checked too.
- asdf (`$ASDF_DATA_DIR/installs/dart`, default `~/.asdf/installs/dart`) and mise (`$MISE_DATA_DIR/installs/dart`, default `$XDG_DATA_HOME/mise/installs/dart` when `XDG_DATA_HOME` is set and `~/.local/share/mise/installs/dart` otherwise; on Windows also `%LOCALAPPDATA%\mise\installs\dart`).
- On Windows the hook checks the children of `Program Files\Dart`, Scoop's version folders in `~/scoop/apps/dart` and Chocolatey's `%SystemDrive%\tools\dart-sdk` (usually `C:\tools\dart-sdk`). If set, `SCOOP` replaces `~/scoop` and `ChocolateyToolsLocation` replaces `%SystemDrive%\tools`.
- On Unix: `/usr/lib/dart`, `/opt/dart-sdk`, `~/dart-sdk`, the Flutter roots `~/flutter`, `/opt/flutter` and `/usr/local/flutter`, Homebrew's `dart` formula in `/opt/homebrew` and `/usr/local` (`opt/dart/libexec` and the Cellar versions), `/opt/dart*`, and last the rest of Homebrew, in the prefixes `$HOMEBREW_PREFIX`, `/opt/homebrew`, `/usr/local`, `/home/linuxbrew/.linuxbrew` and `~/.linuxbrew`: the `dart` formula of the dart-lang tap and the `dart-sdk` formula of homebrew-core (`opt/<formula>/libexec` and the Cellar versions), then the Flutter of the `flutter` cask (`share/flutter`).

Some of these folders lead to another version after an upgrade: Scoop's `current`, mise's `3`, `3.13` and `latest`, and Homebrew's `opt/<formula>`. For those the hook links the folder of the version itself, also when `PATH`, `DART_SDK` or `DART_HOME` names the moving one: `apps\dart\3.14.4`, `installs/dart/3.13.4` or `Cellar/dart/3.13.4/libexec`. So `dart@3.13.4` never runs another Dart. When the manager removes that version, as `brew upgrade` can, `vfox doctor` reports the link as broken. Run `vfox uninstall dart@3.13.4`, then detect again.

If there is no folder for the version, the hook links the moving one, and the link follows future upgrades. The same holds for places with a single folder, such as `/usr/lib/dart`, Chocolatey's `dart-sdk` and the SDK bundled with Flutter.

Each entry carries a note saying where it came from, so you can tell an active `DART_SDK` from an SDK found on `PATH` or installed by mise. vfox's own installs (under `~/.vfox` or `$VFOX_HOME`) are never reported. Duplicate paths and duplicate versions are skipped, so the first match by priority wins. Broken or half-removed directories simply do not appear.

## Version names

A found SDK is named with the bare version from its `version` file, for example `3.13.0` — the same name you would pass to `vfox install dart@3.13.0`. The name must stay linkable: only letters, digits, `.`, `_`, `+` and `-` are allowed, and `latest` is never accepted, so an unreadable or placeholder version file is ignored. Versions already installed or linked in vfox are skipped too.

## Automatic links on install

Dart has no such opt-in feature: installing a Dart SDK never writes a link into another tool's directories (unlike the JDK plugin's `VFOX_JAVA_JDKS_LINKS`). There is no environment variable to set for Dart. Detection only adopts SDKs into vfox, and only when you explicitly run `vfox link --detect dart`.

## Linking by hand

Where `--detect` does not look, point at the directory by hand. It is the SDK home itself — the directory holding the `version` file and `bin/dart`. vfox validates the directory through `EnvKeys`: its `bin` has to hold a command, or the link is refused. It does not look for `dart` in particular, so make sure you point at a Dart SDK:

```bash
vfox link dart@3.13.0 /path/to/dart-sdk
vfox use dart@3.13.0
```

You can choose any version name you like for a manual link; it does not have to match the SDK's `version` file. For example, to give an unpacked SDK a local name:

```bash
vfox link dart@local /opt/dart-sdk
vfox use dart@local
vfox current dart
```

## What uninstall does

`vfox uninstall dart@<version>` removes only the vfox link. The underlying SDK stays exactly where it was: it can still be used directly or linked again, and nothing inside it is changed. Once linked, an SDK found by detection is no different from a downloaded one.

## See also

- [Versions and channels](versions.md) — installing and uninstalling SDKs.
- [Development](development.md) — the Detect hook's contract and tests.
