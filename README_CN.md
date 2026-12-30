# vfox-dart

[中文](README_CN.md) | [English](README.md)

[vfox](https://vfox.dev/) 的 Dart 插件。它从 Google 的 [Dart SDK 官方归档](https://storage.googleapis.com/dart-archive/)安装官方 Dart SDK，并为你当前的 Shell 选中它，让 `dart` 和 `dartaotruntime` 出现在 `PATH` 里。

## 安装

先安装 [vfox](https://github.com/version-fox/vfox)，然后添加插件，安装并选中一个 SDK：

```bash
vfox add dart
vfox install dart@stable
vfox use --global dart@stable
dart --version
```

`dart --version` 会显示当前选中的 SDK。要让 `dart` 出现在 `PATH` 里，需要先把 vfox 挂载到你的 Shell，见[快速入门](https://vfox.dev/zh-hans/guides/quick-start.html)。插件只设置 `PATH`（指向 `<安装根目录>/bin`），不设置其他环境变量。

## 版本与渠道

共有三个发布渠道：`stable`、`dev` 和 `beta`。写渠道名会安装该渠道上最新的版本：

```bash
vfox install dart@latest      # 最新稳定版
vfox install dart@stable      # 最新的 stable
vfox install dart@dev         # 最新的 dev 构建
vfox install dart@beta        # 最新的 beta 构建
```

也可以直接写确切版本号，`use` 同样接受这些写法：

```bash
vfox install dart@3.14.0
vfox use --global dart@3.14.0
vfox current dart             # 当前作用域选中的版本
vfox list dart                # 已安装的 SDK
vfox uninstall dart@3.14.0
```

`vfox search dart` 会列出三个渠道里的所有版本，先列稳定版，再列预发布版，两组内均从新到旧排列；每一条后面的备注就是它所属的渠道（`stable`、`dev` 或 `beta`）。详见 [docs/zh-CN/versions.md](docs/zh-CN/versions.md)。

## 本机已有的 Dart SDK

如果本机已经有 Dart SDK——手工解压的、Flutter 自带的，或者其他工具安装的——`vfox link --detect dart` 会找到它（需要 vfox 1.1.0 或更高版本）并直接链接，不用再下载一份。vfox 会列出找到的 SDK，让你选择链接哪个；`vfox link --detect -y dart` 会全部链接。vfox 里已经安装或链接过的版本会被跳过。

```bash
vfox link --detect dart
```

它会搜索哪些位置、以及怎样手动链接，见[使用本机已有的 SDK](docs/zh-CN/link.md)。

## 平台

插件支持 Linux、macOS 和 Windows 上的 x64 和 arm64。较旧的 Dart 版本还支持 Linux 和 Windows 上的 ia32（32 位 x86）。

| 操作系统 | x64（`amd64` → `x64`） | ia32（`386` → `ia32`） | arm64 |
| --- | --- | --- | --- |
| Linux | `dartsdk-linux-x64-release.zip` | `dartsdk-linux-ia32-release.zip`，stable 最高到 3.8.0 | `dartsdk-linux-arm64-release.zip` |
| macOS | `dartsdk-macos-x64-release.zip` | 不可用 | `dartsdk-macos-arm64-release.zip` |
| Windows | `dartsdk-windows-x64-release.zip` | `dartsdk-windows-ia32-release.zip`，stable 最高到 3.8.0 | `dartsdk-windows-arm64-release.zip` |

较新的 Dart 版本没有 ia32 SDK，所以在 ia32 上 `dart@stable`、`dart@beta` 和 `dart@dev` 会安装失败；请指定一个较旧的版本，例如 `dart@3.8.0`。

部分旧版本没有 arm64 压缩包。所选版本不可用时，报错会列出版本和平台。Windows 上缺少哪些版本，详见[平台支持](docs/zh-CN/platforms.md)。

## 工作原理

插件从 Google Cloud Storage 上的 Dart SDK 官方归档读取版本列表。`Available` 列出 `stable`、`dev` 和 `beta` 三个渠道的版本；`PreInstall` 把渠道名解析成最新版本（读取 `latest/VERSION`），或者匹配一个确切版本，然后返回 SDK 的 ZIP 地址和从归档里 `.sha256sum` 文件取出的 SHA-256 校验和；`EnvKeys` 把 `<安装根目录>/bin` 加到 `PATH` 上。`Detect` 为 `vfox link --detect dart` 查找本机已有的 Dart SDK（需要 vfox 1.1.0 或更高版本）。`PreUse` 选择指定渠道中已安装的最新版本。`PostInstall` 为空操作。插件不解析旧版配置文件，也不使用镜像。详见 [docs/zh-CN/development.md](docs/zh-CN/development.md)。

## 文档

- [版本与渠道](docs/zh-CN/versions.md)：渠道、确切版本、搜索和卸载（[English](docs/versions.md)）
- [使用本机已有的 SDK](docs/zh-CN/link.md)：采用本机上已有的 Dart SDK（[English](docs/link.md)）
- [平台支持](docs/zh-CN/platforms.md)：支持的操作系统与架构组合（[English](docs/platforms.md)）
- [从源码安装](docs/zh-CN/install-from-source.md)：从检出的代码构建插件（[English](docs/install-from-source.md)）
- [开发](docs/zh-CN/development.md)：目录结构、钩子、约定、测试和发布（[English](docs/development.md)）
- [E2E 测试](docs/zh-CN/e2e.md)：Linux 与 Windows 容器测试套件（[English](docs/e2e.md)）
- [变更记录](docs/zh-CN/changes.md)：更新日志（[English](docs/changes.md)）

## 发布这个插件

维护者通过 **Plugin** 工作流发布。步骤和细节见[开发文档的发布一节](docs/zh-CN/development.md#发布)。

## 致谢与链接

- [vfox](https://vfox.dev/) 和 [vfox-plugins](https://github.com/version-fox/vfox-plugins)
- [Dart](https://dart.dev/) 以及 [SDK 官方归档](https://storage.googleapis.com/dart-archive/)
- [plugin-manifest-action](https://github.com/version-fox/plugin-manifest-action)，发布流程由它驱动

本项目使用 Apache License 2.0 授权，见 [LICENSE](LICENSE)。
