# 变更记录

[中文](changes.md) | [English](../changes.md)

按发布版本列出用户能感受到的变化。

## 未发布

- `vfox search dart` 现在将所有稳定版排在预发布版之前，`vfox install dart@latest` 会安装最新稳定版。
- 现在可以在 macOS、Linux 和 Windows 上查询版本并安装原生 arm64 Dart SDK。如果所选版本缺少对应平台的压缩包，安装报错会列出平台和版本（[#21](https://github.com/version-fox/vfox-dart/issues/21)）。
- Windows 上，即使 Dart 不在 `PATH` 中，`vfox link --detect dart` 也能找到通过 Scoop 或 Chocolatey 安装的 Dart。
- 当 `PATH`、`DART_SDK` 或 `DART_HOME` 指向 Scoop 的 `current` 时，检测到对应的版本目录就会链接到该目录。执行 `scoop update` 后，这个链接仍指向原版本。已有的 `current` 链接会继续随 Scoop 升级。要把旧链接改到版本目录，或是 `scoop cleanup dart` 删除了链接指向的目录，请先用 `vfox uninstall dart@<version>` 解除原版本的链接，再运行 `vfox link --detect dart`。
- 对 mise 和 Homebrew，`vfox link --detect dart` 现在也会链接版本自己的目录，而不再链接 mise 的 `3`、`3.13`、`latest` 或 Homebrew 的 `opt/dart`，因为这些目录在升级后会指向另一个 Dart。以前，`dart@3.13.4` 可能会在没有任何提示的情况下运行 3.13.7（[#14](https://github.com/version-fox/vfox-dart/issues/14)）。已有的链接仍会随升级变化：请用 `vfox list dart` 核对路径，对指向这类目录的每个链接，先运行 `vfox uninstall dart@<version>`，再运行 `vfox link --detect dart`。如果管理器删除了该版本（例如执行 `brew upgrade` 之后），`vfox doctor` 会报告链接已失效。
- 在 macOS 和 Linux 上，即使 asdf、mise 或 Homebrew 的目录路径中含有 `$`、反引号、`"` 或两个连续的反斜杠，`vfox link --detect dart` 现在也能找到其中的 SDK。以前，shell 会把这些字符当作自己的语法，因此找不到该目录，而且路径中 `$(...)` 这样的文本会被当作命令执行（[#16](https://github.com/version-fox/vfox-dart/issues/16)）。
- `vfox use dart@stable`、`vfox use dart@beta` 和 `vfox use dart@dev` 现在会在已安装的 SDK 中选取指定渠道的最新版本。如果本机没有该渠道的 SDK，请先用 `vfox install` 安装同一渠道的版本。
- `vfox link --detect dart` 现在会跳过 Flutter 根目录，按 Dart 的版本号链接 Flutter 自带的 SDK。以前，Flutter 3.35 及更早版本可能会被当成另一份 Dart SDK，导致版本号与 Flutter 相同的独立 Dart SDK 无法被发现（[#13](https://github.com/version-fox/vfox-dart/issues/13)）。如果旧版插件已经链接过 Flutter 根目录，`vfox use dart@stable` 仍可能选中这个链接。用 `vfox list dart` 核对各个链接的路径，再用 `vfox uninstall dart@<Flutter 版本号>` 删除指向 Flutter 根目录的链接。Flutter 本身会保留。

## 0.1.4（2026-12-05）

- `vfox link --detect dart` 能找到更多 Homebrew 装的 Dart，macOS 和 Linux 上都可以，`HOMEBREW_PREFIX` 下的也能找到：`flutter` cask 装的 Flutter 自带的 Dart、homebrew-core 的 `dart-sdk` formula，以及 Linux 上 dart-lang tap 的 `dart` formula。以前这些里面只能找到 `/opt/homebrew` 和 `/usr/local` 里的 `dart` formula。

## 0.1.3（2026-11-18）

- 渠道版本列表会读到最后一页。以前某个渠道列表中排在前 1000 项之后的版本会在 `vfox search` 和 `vfox install` 中悄悄缺失。实际上没有版本缺失。
- 版本列表、渠道最新版本或校验和的请求失败时，现在会报告 HTTP 状态（例如 `get version failed: HTTP 503`）或传输错误，而不是出现 Lua 对 nil 拼接的错误。
- 不支持的架构的错误信息现在为 `dart does not support arm64 architecture`。

## 0.1.2（2026-11-17）

- 可用版本现在按数字版本号而非字符串顺序排序，`3.14.0` 会排在 `3.9.4` 之前。这也修复了通过 `Available` 解析 `@latest` 的 vfox 版本上的 `vfox install dart@latest`：现在按版本优先级取最高版本，而不是像 `3.9.4` 这样的字符串排序偶然结果。如需最新稳定版请使用 `dart@stable`。
- 完整的中英双语文档：英文和简体中文的 README（`README.md`、`README_CN.md`），以及 `docs/` 和 `docs/zh-CN/` 下的双语文档页面。
- 更新日志（即本页）。
- **Lint** 工作流里的 Lua 格式与静态检查：`stylua --check .` 和 `lua-language-server --check . --checklevel=Warning`。
- **License** 工作流里用 Apache SkyWalking Eyes 检查 Apache-2.0 许可证头（`.licenserc.yaml`、`.license.tpl`）。
- **Test Plugin** 工作流里由 `vfox plugin test .` 运行的离线钩子测试（`tests/*_test.lua`）。
- Linux 与 Windows 容器 E2E 测试套件（`tests/e2e/`）以及 **E2E** 工作流。
- 仓库基础设施：`stylua.toml`、`.luarc.json`、`.gitattributes`（所有检出使用 LF）、`.dockerignore`、`.github/actionlint.yaml`，以及 `opencode.jsonc`（让本仓库里的 OpenCode 智能体会话不必确认就能执行 `git push *`、`gh pr create *` 和 `gh pr comment *`）。
- 通过 `vfox link --detect dart` 发现本机已有的 Dart SDK（需要 vfox 1.1.0），包括 Flutter 自带的 SDK；详见 `docs/zh-CN/link.md`。
- 离线的 Detect 测试，以及 Linux 和 Windows E2E 套件里的检测检查。

## 0.1.1

- 维护版本。

## 0.1.0

- Dart 插件的首个版本：从 Dart 归档安装官方 Dart SDK，支持 `stable`、`dev` 和 `beta` 渠道以及确切版本号，支持 Linux、macOS 和 Windows 的 x64/ia32。
