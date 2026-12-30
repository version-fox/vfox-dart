# Versions and channels

[中文](zh-CN/versions.md) | [English](versions.md)

Use a channel, an exact version or `latest` after `dart@` in `vfox install` and `vfox use`.

## Channels

There are three release channels: `stable`, `dev` and `beta`. `vfox install` downloads the newest version published on the requested channel.

In vfox 1.1.1, `vfox install dart@latest` and `vfox use --global dart@latest` both select the first search result, the newest stable release. The first command installs it. The second requires it to be installed already. Use `dart@stable` to select the newest stable SDK already installed.

`vfox exec dart@latest -- dart --version` prefers the newest installed stable SDK, even if a newer release is available online. If only a dev SDK is installed, vfox installs the latest stable release before running the command.

```bash
vfox install dart@stable
vfox install dart@dev
vfox install dart@beta
```

`PreInstall` resolves a channel by reading `https://storage.googleapis.com/dart-archive/channels/<channel>/release/latest/VERSION`. That file is JSON with three fields:

```json
{
  "date": "2026-12-01",
  "version": "3.14.2",
  "revision": "00891b1a251ec6b56a9819c6e2fedad7a9de5372"
}
```

`version` is the value installed; `date` is the release date and `revision` the upstream revision. For example, as of 2026-12-05 the latest stable is **3.14.2**, released **2026-12-01**. The SDK is stored under the resolved version number. Installing `@stable` again later can pick up a newer version.

`vfox use --global dart@stable` selects the newest stable SDK already installed. In vfox 1.1.1, `vfox exec dart@stable -- dart --version` also uses that SDK, even if a newer release is available online. The same applies to `@dev` and `@beta`. If the requested channel has no installed SDK, run `vfox install` for that channel first.

A link with the exact channel name takes precedence. For example, after `vfox link dart@stable <path>`, both commands use the linked SDK. vfox does not include copies made with `vfox install --as` in the list passed to this hook. Give copies a distinct name such as `--as my-stable` so that `vfox use` can select them unambiguously.

## Exact versions

A published version can be named directly:

```bash
vfox install dart@3.14.0
vfox use --global dart@3.14.0
```

`PreInstall` matches an exact version against the versions `Available` collects from all three channels. A version that is not published on any channel fails to install. The installed name is the exact version, which is also the name used by `vfox list`, `vfox current` and `vfox uninstall`.

## Searching

```bash
vfox search dart
```

`Available` reads the `channels/<channel>/release/` prefixes for each of the three channels, lists stable releases before pre-releases and sorts each group newest first. Each listed version can be passed to `vfox install`; the note on an entry is the channel it came from:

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

The output is illustrative. A version can appear more than once when it is published on several channels — the note tells you which entry is which. vfox may cache the available list, so a freshly published version can take a while to appear.

## Using, listing and uninstalling

`vfox use` selects an installed version without downloading anything:

```bash
vfox use --global dart@3.14.0
vfox current dart                # selected version in the current scope
vfox list dart                   # installed SDKs
vfox uninstall dart@3.14.0
```

`vfox uninstall` needs the exact installed version, as shown by `vfox list dart`. See [platforms.md](platforms.md) for which SDK archives the plugin can download and [development.md](development.md) for how versions are resolved.
