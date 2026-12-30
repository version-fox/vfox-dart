# Platform support

[中文](zh-CN/platforms.md) | [English](platforms.md)

The plugin selects the matching archive for the platform running vfox from the [Dart SDK archive](https://dart.dev/get-dart/archive). The OS name `darwin` maps to `macos`. The architectures `amd64` and `386` map to `x64` and `ia32`. `arm64` keeps its name.

| OS (`osType`) | x64 (`amd64` → `x64`) | ia32 (`386` → `ia32`) | arm64 |
| --- | --- | --- | --- |
| Linux (`linux`) | `dartsdk-linux-x64-release.zip` | `dartsdk-linux-ia32-release.zip`, [older versions only](#ia32-only-for-older-versions) | `dartsdk-linux-arm64-release.zip` |
| macOS (`darwin` → `macos`) | `dartsdk-macos-x64-release.zip` | not available: vfox has no 32-bit build for macOS | `dartsdk-macos-arm64-release.zip` |
| Windows (`windows`) | `dartsdk-windows-x64-release.zip` | `dartsdk-windows-ia32-release.zip`, [older versions only](#ia32-only-for-older-versions) | `dartsdk-windows-arm64-release.zip` |

vfox verifies each download against its sibling `.sha256sum` file. After unpacking, the install root holds `bin/dart`, `bin/dartaotruntime` and the other tools. `EnvKeys` adds this `bin` directory to `PATH`.

## ia32 only for older versions

On Linux and Windows the last ia32 SDKs are stable `3.8.0`, beta `3.9.0-100.2.beta` and dev `3.9.0-138.0.dev`. On ia32, request a version that has an archive.

```bash
vfox install dart@3.8.0
```

## arm64 availability

Stable arm64 releases start at `1.22.1` on Linux, `2.14.0` on macOS and `2.18.0` on Windows. Windows releases `2.18.3` through `3.2.2` have no arm64 archive. The next one is `3.2.3`.

`vfox search dart` lists releases across architectures. If the checksum request returns HTTP 404, installation stops with the version and platform in the message, for example `Dart SDK 3.2.2 is unavailable for windows-arm64 (checksum HTTP 404)`. There is no fallback to a different architecture.

See [development.md](development.md) for the mapping in the code and [versions.md](versions.md) for how versions are chosen within a supported platform.
