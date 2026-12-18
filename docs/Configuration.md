---
title: Configuration
tags:
  - ketch
  - reference
---

# Configuration

Where ketch keeps things and how its behaviour is set. Everything here is resolved once per run by
`Config.load` in [Config.kt](../ketch-core/src/nativeMain/kotlin/ketch/core/config/Config.kt).

## The ketch root

The root is, in order: the `--root DIR` option, the `KETCH_ROOT` environment variable, or `.ketch`
in the home directory (`USERPROFILE` on Windows). A leading `~` is expanded and a relative path is
made absolute. A variable that is set but empty counts as unset.

| Path under the root | What |
| --- | --- |
| `bin/` | Links (copies on Windows) to the binaries of installed packages; the directory to put on `PATH` |
| `store/<name>/<version>/` | One unpacked package version |
| `cache/` | Cache directory |
| `manifests/<name>.toml` | The user's own manifests, which win over the registry |
| `plugins/` | Source plugins, executables named `ketch-source-<scheme>` |
| `registry/` | The local copy of the package registry; it exists only once the registry was fetched |
| `registry.meta.toml` | Where the registry copy came from and when |
| `config.toml` | The settings below |
| `state.json` | What is installed |
| `stats.db` | The history of installs, upgrades, rollbacks and uninstalls (SQLite) |
| `logs/ketch.log` | The log of each run |
| `.lock` | The lock held by a command that changes the tree |
| `.ketch-root` | A marker written into a root ketch created; `ketch self uninstall` deletes only a root that has it |

Apps (`.app` bundles on macOS) go to the apps directory, which is `/Applications` on macOS and
`<root>/apps` elsewhere unless set.

## config.toml

Every key is optional. An unknown key is refused, so a typo is not silently lost.
`ketch config reset` writes the file with every setting at its default.

| Key | Environment variable | Default | Meaning |
| --- | --- | --- | --- |
| `apps_dir` | `KETCH_APPS_DIR` | `/Applications` on macOS, `<root>/apps` elsewhere | Where apps are placed; must be absolute |
| `github_token` | `KETCH_GITHUB_TOKEN`, then `GITHUB_TOKEN`, then `GH_TOKEN` | none | Token for the GitHub API |
| `prerelease` | `KETCH_PRERELEASE` | `false` | Consider prereleases when resolving the latest release |
| `allow_emulation` | `KETCH_ALLOW_EMULATION` | `true` | Allow installing x86_64 assets on Apple Silicon |
| `link_apps` | `KETCH_LINK_APPS` | `false` | Symlink `.app` bundles instead of copying them |
| `require_checksums` | `KETCH_REQUIRE_CHECKSUMS` | `false` | Refuse to install when the release publishes no checksum |
| `strip_quarantine` | `KETCH_STRIP_QUARANTINE` | `true` | Remove the quarantine flag from code that passes signature checks |
| `auto_update` | `KETCH_AUTO_UPDATE` | `true` | Refresh the package registry before `install` and `upgrade` |
| `emoji` | `KETCH_EMOJI` | `true` | Put an emoji icon in front of status lines |
| `self_repo` | `KETCH_SELF_REPO` | `pyrlyn/ketch` | The repository ketch updates itself from, as `owner/repo` |
| `registry` | `KETCH_REGISTRY` | `pyrlyn/ketch-registry` | The package registry, as `owner/repo` |
| `jobs` | `KETCH_JOBS` | `4`, capped at 16 | How many packages a batch works on at once |
| `log_level` | `KETCH_LOG_LEVEL` | `info` | `off`, `error`, `warn`, `info` or `debug` |
| `log_format` | `KETCH_LOG_FORMAT` | `text` | `text` or `json` |
| `max_download_mib` | `KETCH_MAX_DOWNLOAD_MIB` | `4096` | The largest single download, in MiB; at least 1 |

Rules that apply to all of them:

- The environment variable wins over the file: the file is the standing preference, the variable
  this run's override.
- A boolean variable takes `1`, `true`, `yes` or `on`, and `0`, `false`, `no` or `off`. An empty
  value means unset.
- `root` in `config.toml` has no effect, because the file lives inside the root; ketch warns when
  it finds the key.
- `self_repo` and `registry` must be `owner/repo`. A `github:` prefix is tolerated and dropped.

> [!note]
> `jobs` is read and capped, but a batch install currently works on one package at a time
> whatever its value. See [[Overview#Current state]].

## Command-line switches

These global options apply to every command:

| Option | Effect |
| --- | --- |
| `--root DIR` | Use this ketch root |
| `-v`, `--verbose` | Show what ketch is doing, including every request |
| `-q`, `--quiet` | Only print errors and requested data |
| `--no-color` | Never emit ANSI colour |
| `--no-emoji` | Never put an emoji icon in front of a status line |

## Desktop app

The desktop app keeps only its own preferences (how often to check for updates, prereleases,
notices, open at login). It never stores tokens or a second copy of ketch's settings; those stay
in `config.toml`, which the app shows but does not write.

| Environment variable | Effect |
| --- | --- |
| `KETCH_EXE` | The `ketch` binary the app runs instead of the one packaged in its resources |
| `KETCH_LOOK` | Wear another look: `glass`, `fluent`, `adwaita` or `material` |
