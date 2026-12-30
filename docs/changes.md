# Changes

[中文](zh-CN/changes.md) | [English](changes.md)

What changed in each release, as a user notices it.

## Unreleased

- `vfox search dart` now lists all stable releases before pre-releases. `vfox install dart@latest` installs the newest stable release.
- The plugin now lists and installs native arm64 Dart SDKs on macOS, Linux and Windows. If a release lacks an archive for your platform, the install error names the platform and version ([#21](https://github.com/version-fox/vfox-dart/issues/21)).
- On Windows, `vfox link --detect dart` now finds Dart installed by Scoop or Chocolatey even when Dart is absent from `PATH`.
- When `PATH`, `DART_SDK` or `DART_HOME` points to Scoop's `current`, detection now links the matching version folder if available. That link stays on the same version after `scoop update`. Existing links to `current` still follow upgrades. To move an old link to a version folder, or if `scoop cleanup dart` removes the linked folder, run `vfox uninstall dart@<version>` for the linked version, then `vfox link --detect dart`.
- `vfox link --detect dart` now links the folder of the version for mise and Homebrew too, not mise's `3`, `3.13` or `latest` or Homebrew's `opt/dart`, which lead to another Dart after an upgrade. Before, `dart@3.13.4` could run 3.13.7 without a word ([#14](https://github.com/version-fox/vfox-dart/issues/14)). Links from before still follow upgrades: check the paths with `vfox list dart`, then run `vfox uninstall dart@<version>` and `vfox link --detect dart` for each that names such a folder. If the manager removes the version, for example with `brew upgrade`, `vfox doctor` reports the link as broken.
- On macOS and Linux, `vfox link --detect dart` now finds the SDKs of asdf, mise and Homebrew also when the path of their folder holds a `$`, a backtick, a `"` or two backslashes in a row. Before, the shell read these as its own syntax, so the folder was not found, and text such as `$(...)` in the path was run as a command ([#16](https://github.com/version-fox/vfox-dart/issues/16)).
- `vfox use dart@stable`, `vfox use dart@beta` and `vfox use dart@dev` now select the newest installed SDK on the requested channel. If none is installed, use `vfox install` with the same channel first.
- `vfox link --detect dart` now skips the Flutter root and links the bundled Dart SDK under its own version. Previously, Flutter 3.35 and earlier could appear as a second Dart SDK and hide a standalone Dart release with the same version number ([#13](https://github.com/version-fox/vfox-dart/issues/13)). If an earlier release linked a Flutter root, that link can still win when you run `vfox use dart@stable`. Check the paths with `vfox list dart` and remove the link pointing to the Flutter root with `vfox uninstall dart@<Flutter version>`. This leaves Flutter in place.

## 0.1.4 (2026-12-05)

- `vfox link --detect dart` finds more of what Homebrew installs, on macOS and on Linux, also below `HOMEBREW_PREFIX`: the Dart that comes with a Flutter of the `flutter` cask, the `dart-sdk` formula of homebrew-core and, on Linux, the `dart` formula of the dart-lang tap. Before, of these only the `dart` formula was found, in `/opt/homebrew` and `/usr/local`.

## 0.1.3 (2026-11-18)

- The channel version list is read to its last page. Before, a version listed after the first 1000 entries of a channel was silently missing from `vfox search` and `vfox install`. In practice, no version was missing.
- A failed request for a version list, a channel's latest version or a checksum now reports the HTTP status (for example `get version failed: HTTP 503`) or the transport error, instead of failing with a Lua error about a nil value.
- The error for an unsupported architecture now reads `dart does not support arm64 architecture`.

## 0.1.2 (2026-11-17)

- Sort available versions by numeric precedence instead of string order, so `3.14.0` is listed before `3.9.4`. This also fixes `vfox install dart@latest` on vfox versions that resolve `@latest` from `Available`: it now picks the highest version by precedence instead of a lexicographic artifact such as `3.9.4`. For the newest stable build, use `dart@stable`.
- Full bilingual documentation: English and Simplified Chinese READMEs (`README.md`, `README_CN.md`) plus documentation pages in both languages under `docs/` and `docs/zh-CN/`.
- A changelog (this page).
- Lua lint and format checks in the **Lint** workflow: `stylua --check .` and `lua-language-server --check . --checklevel=Warning`.
- Apache-2.0 license header checks with Apache SkyWalking Eyes (`.licenserc.yaml`, `.license.tpl`) in the **License** workflow.
- Offline hook tests (`tests/*_test.lua`) run by `vfox plugin test .` in the **Test Plugin** workflow.
- Linux and Windows container E2E suites (`tests/e2e/`) and the **E2E** workflow.
- Repository infrastructure: `stylua.toml`, `.luarc.json`, `.gitattributes` (LF on all checkouts), `.dockerignore`, `.github/actionlint.yaml`, and `opencode.jsonc` (lets OpenCode agent sessions run `git push *`, `gh pr create *` and `gh pr comment *` without asking).
- Detect Dart SDKs already on the machine through `vfox link --detect dart` (needs vfox 1.1.0), including Flutter's bundled SDK; `docs/link.md` documents it.
- Offline Detect tests and detection checks in the Linux and Windows E2E suites.

## 0.1.1

- Maintenance release.

## 0.1.0

- First release of the Dart plugin: installs the official Dart SDK from the Dart archive for the `stable`, `dev` and `beta` channels and for exact versions, on Linux, macOS and Windows x64/ia32.
