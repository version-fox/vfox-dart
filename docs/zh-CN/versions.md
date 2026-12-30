# 版本与渠道

[中文](versions.md) | [English](../versions.md)

在 `vfox install` 和 `vfox use` 中，`dart@` 后可以写渠道名、确切版本或 `latest`。

## 渠道

共有三个发布渠道：`stable`、`dev` 和 `beta`。`vfox install` 下载该渠道上发布的最新版本。

在 vfox 1.1.1 中，`vfox install dart@latest` 和 `vfox use --global dart@latest` 都会选择搜索结果中的第一项，即最新稳定版。前者安装该版本，后者要求该版本已安装。要选择本机已安装的最新稳定版，请用 `dart@stable`。

`vfox exec dart@latest -- dart --version` 会优先使用本机已安装的最新稳定版，即使线上有更新的版本。如果本机只有 dev 版，vfox 会先安装最新稳定版，再执行命令。

```bash
vfox install dart@stable
vfox install dart@dev
vfox install dart@beta
```

`PreInstall` 读取 `https://storage.googleapis.com/dart-archive/channels/<channel>/release/latest/VERSION` 来解析渠道。这个文件是 JSON，含三个字段：

```json
{
  "date": "2026-12-01",
  "version": "3.14.2",
  "revision": "00891b1a251ec6b56a9819c6e2fedad7a9de5372"
}
```

其中 `version` 是安装的值，`date` 是发布日期，`revision` 是上游的修订号。例如，截至 2026-12-05，最新的 stable 是 **3.14.2**，发布于 **2026-12-01**。安装后的 SDK 以解析出的版本号命名，以后再次安装 `@stable` 可能会装上更新的版本。

`vfox use --global dart@stable` 选择本机已安装的最新 stable 版本。在 vfox 1.1.1 中，即使线上有更新的版本，`vfox exec dart@stable -- dart --version` 也会使用这个本地版本。`@dev` 和 `@beta` 的选择方式相同。如果本机没有指定渠道的 SDK，请先用 `vfox install` 安装。

与渠道同名的链接优先。例如，执行 `vfox link dart@stable <path>` 后，上述两个命令都会使用链接指向的 SDK。vfox 传给此钩子的列表不包含用 `vfox install --as` 创建的副本。建议给副本起一个与渠道不同的名字，例如 `--as my-stable`，这样就能用 `vfox use` 明确选中它。

## 确切版本

已经发布的版本可以直接写出来：

```bash
vfox install dart@3.14.0
vfox use --global dart@3.14.0
```

`PreInstall` 会把确切版本和 `Available` 从三个渠道收集到的版本做匹配。任何渠道都没有发布的版本会安装失败。安装后的名字就是那个确切版本，`vfox list`、`vfox current` 和 `vfox uninstall` 用的也是这个名字。

## 搜索

```bash
vfox search dart
```

`Available` 读取三个渠道各自的 `channels/<channel>/release/` 前缀，先列出稳定版，再列出预发布版，每组按从新到旧排序。列出的每个版本都能传给 `vfox install`；每条后面的备注是它来自哪个渠道：

```
$ vfox search dart
Available versions:
  - 3.14.2 (stable)
  - 3.14.1 (stable)
  - 3.14.0 (stable)
  ...
  - 3.15.0-196.0.dev (dev)
  - 3.15.0-118.1.beta (beta)
  ...
```

上面的输出只是示意。一个版本在多个渠道都发布时可能出现多次——备注能告诉你每一条对应哪个渠道。vfox 可能缓存可用列表，所以刚发布的版本可能要过一会儿才会出现。

## 使用、列出与卸载

`vfox use` 只是选中一个已安装的版本，不会下载任何东西：

```bash
vfox use --global dart@3.14.0
vfox current dart                # 当前作用域选中的版本
vfox list dart                   # 已安装的 SDK
vfox uninstall dart@3.14.0
```

`vfox uninstall` 需要的是确切的安装版本，也就是 `vfox list dart` 显示的名字。插件能下载哪些 SDK 归档见 [platforms.md](platforms.md)；版本如何解析见 [development.md](development.md)。
