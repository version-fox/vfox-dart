# 平台支持

[中文](platforms.md) | [English](../platforms.md)

插件从 [Dart SDK 官方归档](https://dart.dev/get-dart/archive)选取与 vfox 运行平台匹配的压缩包。平台名 `darwin` 对应 `macos`。架构名 `amd64` 对应 `x64`，`386` 对应 `ia32`，`arm64` 保持不变。

| 操作系统（`osType`） | x64（`amd64` → `x64`） | ia32（`386` → `ia32`） | arm64 |
| --- | --- | --- | --- |
| Linux（`linux`） | `dartsdk-linux-x64-release.zip` | `dartsdk-linux-ia32-release.zip`，[仅限较旧版本](#ia32-仅限较旧版本) | `dartsdk-linux-arm64-release.zip` |
| macOS（`darwin` → `macos`） | `dartsdk-macos-x64-release.zip` | 不可用：vfox 没有 macOS 的 32 位构建 | `dartsdk-macos-arm64-release.zip` |
| Windows（`windows`） | `dartsdk-windows-x64-release.zip` | `dartsdk-windows-ia32-release.zip`，[仅限较旧版本](#ia32-仅限较旧版本) | `dartsdk-windows-arm64-release.zip` |

vfox 用同名的 `.sha256sum` 文件校验每个压缩包。解压后，安装根目录里有 `bin/dart`、`bin/dartaotruntime` 等，`EnvKeys` 把 `PATH` 指向该 `bin` 目录。

## ia32 仅限较旧版本

在 Linux 和 Windows 上，带 ia32 SDK 的最新版本是 stable `3.8.0`、beta `3.9.0-100.2.beta` 和 dev `3.9.0-138.0.dev`。在 ia32 上，请指定有对应压缩包的版本。

```bash
vfox install dart@3.8.0
```

## arm64 版本范围

stable 渠道从 Linux `1.22.1`、macOS `2.14.0`、Windows `2.18.0` 开始提供 arm64 SDK。Windows 上的 `2.18.3` 至 `3.2.2` 缺少 arm64 压缩包，`3.2.3` 恢复提供。

`vfox search dart` 会列出所有架构的版本。校验文件返回 HTTP 404 时，安装会停止并显示版本和平台，例如 `Dart SDK 3.2.2 is unavailable for windows-arm64 (checksum HTTP 404)`。插件不会改用其他架构的压缩包。

代码里的映射见 [development.md](development.md)；在受支持平台上如何选择版本见 [versions.md](versions.md)。
