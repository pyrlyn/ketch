---
title: Usage
tags:
  - ketch
  - guide
---

# Usage

How to get ketch running and what its two front ends offer. Settings are in [[Configuration]].

## Getting ketch

On Apple Silicon macOS and x86-64 Linux, [install.sh](../install.sh) installs the newest release,
prereleases included:

```bash
curl -fsSL https://raw.githubusercontent.com/pyrlyn/ketch/main/install.sh | sh
```

It checks the archive against the release's `SHA256SUMS` and runs `ketch self install` from it.
`--version 0.0.4` picks a release and `--link-dir DIR` also links ketch into a directory that is
already on `PATH`; pass them after `sh -s --`. Windows has no install script yet.

Or build it from this repository ([[building|Building]]):

```bash
mise install
mise run build
./ketch/build/bin/macosArm64/debugExecutable/ketch.kexe --version
```

`mise run release` links the optimised release binary for macOS arm64. The release workflow packs
the release binaries of macOS arm64, Linux x64 and Windows x64 as `tar.gz` archives with checksum
files ([[CI#Releasing]]).

From a binary, `ketch self install` installs that release of ketch as a package into its own store
and bin directory, and `ketch path install` puts the bin directory on `PATH`.

## The command line

```bash
ketch install owner/repo     # install from a GitHub repository's releases
ketch list                   # installed and available packages
ketch upgrade                # every unpinned package to its latest release
ketch uninstall repo         # remove it again
```

`ketch --help` and `ketch <command> --help` list every option. The command tree is declared in
[PackageCommands.kt](../ketch/src/nativeMain/kotlin/ketch/cli/PackageCommands.kt) and
[ToolCommands.kt](../ketch/src/nativeMain/kotlin/ketch/cli/ToolCommands.kt).

### Naming a package

A package argument is one of:

| Form | Meaning |
| --- | --- |
| `owner/repo` | A GitHub repository |
| `scheme:id` | An explicit source, such as `github:cli/cli` or a plugin's scheme |
| `local:<path>` | An archive, a binary, a symlink to either, or a `.app` on this machine (also `--path`) |
| `name` | An alias looked up in the user's manifests, the registry and the built-in registry |

Any of them may carry `@version` to ask for an exact tag, for example
`BurntSushi/ripgrep@14.1.0`. Without it ketch takes the latest release.

### Packages

| Command | What it does |
| --- | --- |
| `install` (`i`) | Install one or more packages. Options include `--force`, `--pre`, `--draft`, `--no-link`, `--require-checksum`, `--allow-unverified`, `--asset NAME`, `--bin NAME`, `--name NAME`, `--path PATH`, `-j N`, `-y` |
| `uninstall` (`remove`, `rm`) | Remove installed packages |
| `upgrade` | Upgrade the named packages, or every unpinned one; `--dry-run` reports only |
| `rollback` | Switch a package back to a version still on disk (`--to VERSION`) |
| `prune` | Remove retained versions according to the retention policy (`--keep N` updates it) |
| `pin`, `unpin` | Hold a package at its current version, or release it |
| `link`, `unlink` | Re-create or remove a package's links, keeping it installed |
| `import winget`, `import brew`, `import linux` | Turn a winget, Homebrew, Arch or AUR package into a ketch manifest and install it |

### Looking things up

| Command | What it does |
| --- | --- |
| `list` (`ls`) | Installed and available packages; `list local` and `list remote` narrow it |
| `outdated` | Installed packages that have a newer release |
| `info` (`show`) | Details about a package, installed or not; `--assets` shows how each asset scored |
| `releases` | A package's releases, newest first |
| `why` | Explain how a package would be resolved, without installing it |
| `changelog` | The package's own changelog, or its release notes |
| `search` | Search GitHub for installable repositories |
| `history` | What was installed, upgraded and removed, newest first |
| `stats` | A summary of everything ketch has recorded |

Most of these take `--json`. Data goes to stdout so it can be piped; progress and warnings go to
stderr.

### Reproducing a setup

| Command | What it does |
| --- | --- |
| `lock` | Write `ketch.lock` from what is installed; `--check` reports drift and writes nothing |
| `sync` | Install everything `ketch.lock` names, at the versions it names; `--prune` also removes what it does not name |

### Registry and manifests

| Command | What it does |
| --- | --- |
| `update` | Refresh the local copy of the package registry |
| `config create` | Write a package file (`ketch.toml`) by answering questions |
| `config reset` | Reset `config.toml` in the ketch root to the defaults |
| `registry validate` | Validate a registry tree the way its pre-push hook does |
| `registry status` | Show the local registry copy's age and source, without fetching |
| `registry push` | Compare a project's `ketch.toml` with the registry's copy and open a pull request |
| `plugin list`, `plugin dir` | Show discovered source plugins and where they are loaded from |

Most projects need no manifest: ketch infers one from `owner/repo`. The manifest fields are
described in [[MANIFESTS|Manifests]] and the registry layout in [[REGISTRY|The package registry]].

### ketch itself

| Command | What it does |
| --- | --- |
| `doctor` | Check the environment and the install tree; `--fix` repairs the `PATH` setup |
| `path install`, `path uninstall`, `path status` | Put the bin directory on `PATH`, take it off, or show which shells are set up |
| `self install`, `self upgrade`, `self version`, `self uninstall` | Manage ketch's own installation |
| `completions <shell>` | Print a completion script for bash, elvish, fish, powershell or zsh; `--install` writes it into the shell's user completion directory |

## The desktop app

```bash
mise run desktop
```

The app shows the same data as the command line through these screens: Discover (browse and
search the registry and GitHub), Installed, Updates, Activity (the running operation and a log),
Doctor and Settings, plus a page per package with its details and changelog. It also has a tray
icon with the pending updates, posts a notice when updates are found, and opens a package's page
from a `ketch://package/<name>` link. A link can only open a page; it never installs or removes
anything.

`mise run desktop` and the packaged app run the release `ketch`. `mise run package-dmg`,
`package-deb` or `package-msi` builds the installer for the host system with that binary inside.
Set `KETCH_LOOK` to see another system's look and `KETCH_EXE` to run another `ketch`
([[Configuration#Desktop app]]).

The app's text is in English only for now; how to add a language is described under
"Localization" in [plan/README.md](../plan/README.md).
