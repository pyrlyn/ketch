---
title: Overview
tags:
  - ketch
  - overview
---

# Overview

ketch is a package manager that installs command-line tools and apps from the releases a project
already publishes on GitHub. It needs no formula for most projects: `ketch install owner/repo`
picks the release asset that suits the machine, checks it against the published checksum, unpacks
it into a versioned store and links its binaries onto `PATH`. Every install is recorded, so a
package can be upgraded, rolled back to a version still on disk, pinned, or removed cleanly.

It is for people who install developer tools on macOS, Linux and Windows and want one tool that
takes what upstream ships, without taps or a build step.

## What is in this repository

This is the Kotlin implementation of ketch. It is a port of the earlier Rust ketch, which lives in
[pyrlyn-archive/ketch](https://github.com/pyrlyn-archive/ketch) and remains the source of truth for
behaviour: the command line, its output, `config.toml`, manifests, `ketch.lock`, `state.json`, the
`~/.ketch` layout and `stats.db` are kept interchangeable with it.

Two things are built here:

- **`ketch`**, the command line, a Kotlin/Native executable for macOS arm64, Linux x64
  and Windows x64. Linux arm64 builds from source, but no release has it.
- **Ketch desktop**, one Compose Multiplatform app on the JVM for macOS, Windows and Linux. It runs
  the native `ketch` as a child process (`ketch serve`) and talks to it over a JSON-lines protocol.
  It wears a different look per system: Liquid Glass on macOS, a Windows 11 look on Windows, an
  Adwaita-style look on Linux, and Material 3 elsewhere and, on Windows and Linux, under high
  contrast.

See [[Usage]] for what each offers and [[Data flow]] for how they fit together.

## Current state

The version is `0.0.4` (`VERSION` in
[Version.kt](../ketch-core/src/commonMain/kotlin/ketch/core/Version.kt)); the README calls the
project an early port.

Working today, as the code and the CI pipeline show:

- The whole command tree of Rust ketch is declared and dispatched: install, uninstall, list,
  outdated, info, releases, why, changelog, search, history, stats, update, upgrade, rollback,
  prune, pin, unpin, link, unlink, lock, sync, doctor, import, config, registry, path, plugin,
  self, completions and man.
- Sources: GitHub releases, local files (`local:<path>`) and external source plugins.
- Archives: tar, zip, gzip, bzip2 and xz on every target, plus `.dmg` and `.pkg` on macOS.
- `ketch serve` and the desktop app with its four looks, tray menu, update notices and
  `ketch://package/<name>` links.
- CI builds and tests Linux x64, macOS arm64 and Windows x64 on every push and pull request
  ([[CI]]).

Not there yet:

- **Publisher signatures.** sigstore, minisign and OpenPGP verification are not implemented
  (task T14). A manifest whose `trust` table requires a signature is refused with an error; one
  that only warns installs on its checksum alone
  ([Verify.kt](../ketch-core/src/nativeMain/kotlin/ketch/core/trust/Verify.kt)).
- **Parallel installs.** `--jobs` is accepted, but a batch installs one package at a time. The
  reason and the planned fix are in [roadmap.md](../roadmap.md).
- **The full-screen terminal UI** of Rust ketch (`src/tui`) is not ported; the roadmap lists it.
- **Release and docs work** (task T15): there is no install script for Windows and no Linux arm64
  binary yet.
  The desktop app's package version is a fixed `1.0.0` until then.
- The desktop app does not update itself; [ideas.md](../ideas.md) holds the idea.

The port map and the decisions behind it are in [plan/README.md](../plan/README.md).

## Related pyrlyn projects

The build depends on shared builds from [pyrlyn/packages](https://github.com/pyrlyn/packages),
included as Gradle composite builds:

| Build | What ketch takes from it |
| --- | --- |
| `shared-settings` | Kotlin/Native targets, release-size options, ktlint, detekt, the optional remote build cache |
| `pyrlyn-kit` | Files, TOML, YAML, semver, HTTP, SQLite, child processes, archives, the command-line parser, status icons |
| `pyrlyn-snapshot` | Snapshot assertions for the tests |
| `pyrlyn-glass`, `pyrlyn-fluent`, `pyrlyn-adwaita` | The components of the desktop app's macOS, Windows and Linux looks |

At run time ketch resolves short package names against the registry repository
`pyrlyn/ketch-registry` and updates itself from `pyrlyn/ketch`; both can be changed in
[[Configuration]].
