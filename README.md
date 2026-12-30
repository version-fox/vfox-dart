# vfox-dart

[中文](README_CN.md) | [English](README.md)

Dart plugin for [vfox](https://vfox.dev/). It installs the official Dart SDK from Google's [Dart SDK archive](https://storage.googleapis.com/dart-archive/) and selects it for your shells, so that `dart` and `dartaotruntime` are on your `PATH`.

## Install

After installing [vfox](https://github.com/version-fox/vfox), add the plugin, then install and select an SDK:

```bash
vfox add dart
vfox install dart@stable
vfox use --global dart@stable
dart --version
```

`dart --version` reports the SDK you selected. For `dart` to be on your `PATH`, vfox has to be hooked into your shell — see the [quick start](https://vfox.dev/guides/quick-start.html). The plugin sets only `PATH` (to `<install-root>/bin`); it sets no other environment variable.

## Versions and channels

There are three release channels: `stable`, `dev` and `beta`. A channel name installs the newest version published on that channel:

```bash
vfox install dart@latest      # newest stable
vfox install dart@stable      # newest stable
vfox install dart@dev         # newest dev build
vfox install dart@beta        # newest beta build
```

An exact version works too, and the same names work with `use`:

```bash
vfox install dart@3.14.0
vfox use --global dart@3.14.0
vfox current dart             # selected version in this scope
vfox list dart                # installed SDKs
vfox uninstall dart@3.14.0
```

`vfox search dart` lists stable releases first, then pre-releases, newest first within each group; the note on each entry is the channel it came from (`stable`, `dev` or `beta`). See [versions.md](docs/versions.md).

## Already installed SDKs

If a Dart SDK is already on the machine — unpacked by hand, bundled with Flutter, or installed by another tool — `vfox link --detect dart` finds it (needs vfox 1.1.0 or later) and links it without downloading another copy. vfox lists what it found and links what you pick; `vfox link --detect -y dart` links everything. SDKs already installed or linked in vfox are skipped.

```bash
vfox link --detect dart
```

See [Using SDKs already on the machine](docs/link.md) for what is searched and how manual linking works.

## Platforms

The plugin supports x64 and arm64 on Linux, macOS and Windows. Older Dart releases also support ia32 (32-bit x86) on Linux and Windows.

| OS | x64 (`amd64` → `x64`) | ia32 (`386` → `ia32`) | arm64 |
| --- | --- | --- | --- |
| Linux | `dartsdk-linux-x64-release.zip` | `dartsdk-linux-ia32-release.zip`, stable up to 3.8.0 | `dartsdk-linux-arm64-release.zip` |
| macOS | `dartsdk-macos-x64-release.zip` | not available | `dartsdk-macos-arm64-release.zip` |
| Windows | `dartsdk-windows-x64-release.zip` | `dartsdk-windows-ia32-release.zip`, stable up to 3.8.0 | `dartsdk-windows-arm64-release.zip` |

Newer Dart releases have no ia32 SDK, so on ia32 `dart@stable`, `dart@beta` and `dart@dev` fail to install; name an older version such as `dart@3.8.0`.

Some older releases lack an arm64 archive. If the selected version is unavailable, the error names the version and platform. See [platform support](docs/platforms.md) for the Windows release gap.

## How it works

The plugin reads version listings from the official Dart SDK archive on Google Cloud Storage. `Available` lists versions from the `stable`, `dev` and `beta` channels; `PreInstall` resolves a channel to its latest version (from `latest/VERSION`) or matches an exact version, then returns the SDK ZIP URL and its SHA-256 checksum from the archive's `.sha256sum` file; `EnvKeys` puts `<install-root>/bin` on `PATH`. `Detect` finds Dart SDKs already on the machine for `vfox link --detect dart` (vfox 1.1.0+). `PreUse` selects the newest installed version of a requested channel. `PostInstall` does nothing. There is no legacy-file parsing or mirror support. See [development.md](docs/development.md).

## Documentation

- [Versions and channels](docs/versions.md) — channels, exact versions, searching and uninstalling ([中文](docs/zh-CN/versions.md))
- [Using SDKs already on the machine](docs/link.md) — adopt Dart SDKs found on this machine ([中文](docs/zh-CN/link.md))
- [Platform support](docs/platforms.md) — supported OS and architecture combinations ([中文](docs/zh-CN/platforms.md))
- [Install from source](docs/install-from-source.md) — build the plugin from a checkout ([中文](docs/zh-CN/install-from-source.md))
- [Development](docs/development.md) — layout, hooks, contracts, tests and releasing ([中文](docs/zh-CN/development.md))
- [E2E tests](docs/e2e.md) — the Linux and Windows container suites ([中文](docs/zh-CN/e2e.md))
- [Changes](docs/changes.md) — changelog ([中文](docs/zh-CN/changes.md))

## Releasing this plugin

Maintainers release from the **Plugin** workflow. The steps and the details are in [development.md → Releasing](docs/development.md#releasing).

## Thanks and links

- [vfox](https://vfox.dev/) and [vfox-plugins](https://github.com/version-fox/vfox-plugins)
- [Dart](https://dart.dev/) and the [official SDK archive](https://storage.googleapis.com/dart-archive/)
- [plugin-manifest-action](https://github.com/version-fox/plugin-manifest-action), which powers releases

Licensed under the Apache License 2.0; see [LICENSE](LICENSE).
