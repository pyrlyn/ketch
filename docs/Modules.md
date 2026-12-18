---
title: Modules
tags:
  - ketch
  - module
---

# Modules

The Gradle build `ketch-kotlin` has four modules, declared in
[settings.gradle.kts](../settings.gradle.kts), plus the convention plugins in `buildSrc/`. How they
work together is in [[Data flow]].

| Module | Kind | Targets |
| --- | --- | --- |
| `:ketch-core` | Kotlin Multiplatform library | macosArm64, mingwX64, and linuxX64 and linuxArm64 with `-Pdiffuser.allTargets=true` |
| `:ketch-wire` | Kotlin Multiplatform library | the same native targets, plus jvm |
| `:ketch` | Kotlin/Native executable | the same native targets |
| `:desktop` | Compose Multiplatform desktop app | JVM 21 |

## ketch-core

The port of Rust ketch's `crates/ketch-core`: everything ketch does, with no printing. Front ends
render its events. Packages are named `ketch.core.<rust module>`, one per Rust module.

Source sets follow what the code needs: `commonMain` for pure logic that every host tests,
`nativeMain` for file, process and network code, `unixMain` for what macOS and Linux share,
`macosMain`, `linuxMain` and `mingwMain` for one system each.

Depends on `kotlinx-io`, `kotlinx-coroutines`, `kotlinx-serialization-json`,
`org.kotlincrypto.hash:sha2`, SQLDelight (for `stats.db`), and from `pyrlyn-kit`: `toml`,
`toml-aot`, `yaml-aot`, `semver`, `http-ktor`, `db-sqldelight`, `fs`, `process`, `archive`, and
`db-room` on macOS and Linux or `db-native` on Windows.

| Package | Purpose |
| --- | --- |
| `config` | `Config`: the root, `config.toml` and the environment, resolved once per run. Repository names and path-component guards. |
| `model` | Manifests, package references and specs, releases, targets, versions, the installed record, trust policy types. |
| `manifest` | Turns what the user typed into a `Manifest` through the four tiers; writes user manifests. Holds the built-in registry. |
| `registry` | The package registry: download, validation, the local copy and its metadata. |
| `source` | The `Source` interface and its GitHub, local and plugin implementations; checksum files. |
| `resolve` | The resolution trace shared by install and `ketch why`. |
| `platform` | The `Platform` interface: asset scoring, placement and local trust checks per operating system (macOS, Linux, Windows backends). |
| `http` | The one HTTP client; downloads hash while they stream. |
| `hash` | Streaming SHA-256 behind ketch's own interface. |
| `extract` | Archive detection by content, the tar and zip extractors, size budgets, the member-path guard; `.dmg` and `.pkg` on macOS. |
| `install` | The install pipeline (request, prepare, checks, commit, the store, batches) and what changes an install afterwards: uninstall, relink, unlink, pin, rollback, prune. |
| `state` | `state.json` and the lock that serialises commands over one root. |
| `stats` | `stats.db`, the append-only history, through SQLDelight. |
| `lockfile` | `ketch.lock`: writing it, checking drift, the plan `ketch sync` applies. |
| `listing` | What `ketch list` and `ketch outdated` show. |
| `info`, `releases`, `changelog` | What `ketch info`, `ketch releases` and `ketch changelog` know, gathered once for every front end. |
| `doctor` | The environment and install-tree checks. |
| `shell` | Putting the bin directory on `PATH`: startup-file blocks on Unix, the user environment and PowerShell profiles on Windows. |
| `selfupdate` | `ketch self install`, `upgrade` and `uninstall`. |
| `importer` | Converts a winget, Homebrew, Arch or AUR package into a ketch manifest. |
| `push` | `ketch registry push`: the diff against the registry's copy and the pull request over the GitHub REST API. |
| `hooks` | Lifecycle hooks from a manifest's `[hooks]` table, allowed only for the user's own manifests. |
| `trust` | Holding an asset to a manifest's `trust` table; the verifiers are not implemented yet. |
| `process` | Finding and stopping processes that hold a file being replaced. |
| `report` | The `Event`s the core reports and the `Reporter` that receives them. |
| `decide`, `binchoice` | The questions the core asks its caller, and the rule for which binary a package links. |
| `cancel` | The cooperative cancel token a long-lived host hands to an operation. |
| `link` | Parsing `ketch://package/<name>` links. |
| `wizard` | The rules behind `ketch config create`. |
| `tomlfile` | Reading, writing and describing every TOML file ketch owns. |
| `log` | The log file, its levels and formats. |
| `error` | `KetchError`, the one error hierarchy. |
| `extra` | The extra files a manifest's `extra_paths` places, and ketch's own man pages and completion scripts. |
| `diff`, `text`, `fsio` | Line diffs, shared text helpers, file-write conventions. |

Tests sit beside each source set; `nativeTest` reads fixtures from
[ketch-core/fixtures/rust](../ketch-core/fixtures/rust), which are copied from the Rust tree.

## ketch-wire

The records and the JSON-lines protocol between `ketch serve` and the desktop app, the port of the
surface of Rust ketch's `crates/ketch-ffi`. It is built for native and JVM because the two ends
run on different runtimes. It depends only on `kotlinx-serialization-json`.

| File | Contents |
| --- | --- |
| [Protocol.kt](../ketch-wire/src/commonMain/kotlin/ketch/wire/Protocol.kt) | `PROTOCOL`, the shared `Wire.json` setup, `ServeMessage`, `AppMessage`, `Outcome` |
| [Call.kt](../ketch-wire/src/commonMain/kotlin/ketch/wire/Call.kt) | `Call`, one case per operation, and `resultSerializer` for the value each returns |
| [Events.kt](../ketch-wire/src/commonMain/kotlin/ketch/wire/Events.kt) | `Event`, `Stage`, `TaskKind`, `Question`, `Answer`, the wire `KetchError` |
| [Records.kt](../ketch-wire/src/commonMain/kotlin/ketch/wire/Records.kt) | The plain records a call returns: `Package`, `Installed`, `Upgrade`, `PackageInfo`, `Check` and others |
| [Scenario.kt](../ketch-wire/src/commonMain/kotlin/ketch/wire/Scenario.kt) | The shape of a contract scenario file |

The protocol is described in [[Serve protocol]].

## ketch

The `ketch` executable: the port of Rust ketch's `src/`. Entry point `ketch.cli.main`. Depends on
`:ketch-core`, `:ketch-wire` and `pyrlyn-kit`'s `cli`, `icons` and `fs`.

| Package | Purpose |
| --- | --- |
| `ketch.cli` | `main`, the command tree (`ketchCli()` in [Cli.kt](../ketch/src/nativeMain/kotlin/ketch/cli/Cli.kt), with [PackageCommands.kt](../ketch/src/nativeMain/kotlin/ketch/cli/PackageCommands.kt) and [ToolCommands.kt](../ketch/src/nativeMain/kotlin/ketch/cli/ToolCommands.kt)), shell completion, man pages, the `serve` intercept |
| `ketch.cmd` | The command implementations: packages (`Pkg.kt`), listings (`Query.kt`), one-package queries (`Inspect.kt`), history and stats (`Record.kt`), lock and sync (`Sync.kt`), import, registry, the config questionnaire, and ketch's own setup (`System.kt`) |
| `ketch.ui` | The only place the binary prints: status lines, tables, progress bars and spinners, prompts, and the terminal as the core's reporter and decider |
| `ketch.serve` | `Server`, the JSON-lines loop, and `KetchCore`, which maps each `Call` onto the core |

The module's tests include an end-to-end suite (`ketch.e2e`) that runs the linked `ketch` as a
child process against fixture archives and a stand-in remote on loopback, the `trycmd` cases in
[ketch/src/nativeTest/cases](../ketch/src/nativeTest/cases) and Rust ketch's snapshots in
[ketch/src/nativeTest/snapshots](../ketch/src/nativeTest/snapshots). On Windows the build also
links `fake-tool`, a small program the tests use in place of another tool.

## desktop

The Compose Multiplatform desktop app, package `ketch.desktop`, main class
`ketch.desktop.MainKt`. Depends on `:ketch-wire`, Compose (Material 3, resources), the three look
packages, `kotlinx-coroutines-swing`, a Markdown renderer for changelogs, and JNA.

| Package | Purpose |
| --- | --- |
| `ketch.desktop` | `main`, the window, the tray, `ketch://` link intake, platform window details |
| `core` | `Core`, the app's view of the core; `ServeCore`, which runs `ketch serve` as a child process |
| `store` | `KetchStore`, the app's one source of state; `StoreState`, the immutable snapshot the screens show; update notices |
| `settings` | The app's own preferences and the open-at-login switch |
| `strings` | Access to the strings in [strings.xml](../desktop/src/main/composeResources/values/strings.xml) outside composition |
| `ui` | What every look shares: theme and tokens, the tray model, dialogs, the Activity log, summaries |
| `ui.glass`, `ui.fluent`, `ui.adwaita`, `ui.screens` | The screens in the macOS, Windows, Linux and Material 3 looks |

The app keeps no copy of ketch's settings and no tokens; those stay in the core's `config.toml`.
Its tests run on `FakeCore`, which replays the contract scenarios in
[desktop/contract](../desktop/contract/README.md), and on the real `ketch` through `ServeCore`.
The end-to-end screenshot tests are a separate Gradle task ([[building|Building]]).

## buildSrc

Two convention plugins in [buildSrc/src/main/kotlin](../buildSrc/src/main/kotlin):

- `ketch.kmp`: a Kotlin Multiplatform module with serialization, the source-set hierarchy
  (`native` over `unix` over `apple` and `linux`), warnings as errors, and tests that run from the
  module directory.
- `ketch.compose`: the JVM Compose app, JVM toolchain 21, warnings as errors.

The native targets themselves, ktlint and detekt come from the `shared.settings.native` plugin of
`shared-settings`, applied in the root [build.gradle.kts](../build.gradle.kts). The root build also
points `HOME`, `USERPROFILE` and `KETCH_HOME` of every native test run at `build/test-home`.
