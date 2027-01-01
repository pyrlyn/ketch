---
title: Status
release_status: prerelease
release_tag: v0.0.4
tags:
  - ketch
  - guide
  - status
---

# Status

## Installation

The current preview is [v0.0.4](https://github.com/pyrlyn/ketch/releases/tag/v0.0.4), a published prerelease, not a stable release. It provides command-line binaries; the desktop app is not part of this release.

### Homebrew (Apple Silicon macOS)

```sh
brew tap pyrlyn/tap
brew install --cask ketch
```

Follow the cask's PATH caveat for `~/.ketch/bin`, then run `ketch --version`.
This cask bootstraps ketch's own installation and is pinned to the preview release.

### Install script (Apple Silicon macOS and x86-64 Linux)

```sh
curl -fsSL https://raw.githubusercontent.com/pyrlyn/ketch/main/install.sh | sh
```

It installs the newest release, prereleases included, after checking it against the release's
`SHA256SUMS`. See [Usage](Usage.md#getting-ketch) for its options.

### GitHub Releases (macOS, Linux and Windows)

Choose your platform's archive from the [v0.0.4 prerelease](https://github.com/pyrlyn/ketch/releases/tag/v0.0.4):

- [Apple Silicon macOS](https://github.com/pyrlyn/ketch/releases/download/v0.0.4/ketch-v0.0.4-aarch64-apple-darwin.tar.gz)
- [Linux x86-64](https://github.com/pyrlyn/ketch/releases/download/v0.0.4/ketch-v0.0.4-x86_64-unknown-linux-gnu.tar.gz)
- [Windows x86-64](https://github.com/pyrlyn/ketch/releases/download/v0.0.4/ketch-v0.0.4-x86_64-pc-windows-gnu.tar.gz)

Verify the archive against [SHA256SUMS](https://github.com/pyrlyn/ketch/releases/download/v0.0.4/SHA256SUMS)
or the accompanying `.sha256` file before extracting. Run the unpacked executable with
`--version`. The `ketch self install` and `ketch path install` commands manage its own
installation and PATH setup; see [Usage](Usage.md#getting-ketch).

There is no verified mise installation recipe for this preview. mise is used to develop
and build from source, not as the end-user installation method.
