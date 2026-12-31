> [!WARNING]
> **In development.** This project has no stable release yet.

<h1><picture><source media="(prefers-color-scheme: dark)" srcset="assets/logo-dark.svg"><img src="assets/logo.svg" width="32" height="32" align="absmiddle" alt=""></picture> ketch</h1>

Install any CLI tool or app straight from its GitHub releases — no formula, checked against the published checksum, versioned, and cleanly removable.

## Install Ketch (preview)

The current preview is [v0.0.4](https://github.com/pyrlyn/ketch/releases/tag/v0.0.4), a published prerelease, not a stable release. It provides command-line binaries; the desktop app is not part of this release.

### Homebrew (Apple Silicon macOS)

```sh
brew tap pyrlyn/tap
brew install --cask ketch
```

Follow the cask's PATH caveat for `~/.ketch/bin`, then run `ketch --version`.
This cask bootstraps ketch's own installation and is pinned to the preview release.

### GitHub Releases (macOS, Linux and Windows)

Choose your platform's archive from the [v0.0.4 prerelease](https://github.com/pyrlyn/ketch/releases/tag/v0.0.4):

- [Apple Silicon macOS](https://github.com/pyrlyn/ketch/releases/download/v0.0.4/ketch-v0.0.4-aarch64-apple-darwin.tar.gz)
- [Linux x86-64](https://github.com/pyrlyn/ketch/releases/download/v0.0.4/ketch-v0.0.4-x86_64-unknown-linux-gnu.tar.gz)
- [Windows x86-64](https://github.com/pyrlyn/ketch/releases/download/v0.0.4/ketch-v0.0.4-x86_64-pc-windows-gnu.tar.gz)

Verify the archive against [SHA256SUMS](https://github.com/pyrlyn/ketch/releases/download/v0.0.4/SHA256SUMS)
or the accompanying `.sha256` file before extracting. Run the unpacked executable with
`--version`. The `ketch self install` and `ketch path install` commands manage its own
installation and PATH setup; see [Usage](docs/Usage.md#getting-ketch).

There is no verified mise installation recipe for this preview. mise is used to develop
and build from source, not as the end-user installation method.

See [release status and installation](docs/Status.md).

This is the Kotlin implementation of ketch. The earlier Rust tree lives in [pyrlyn-archive/ketch](https://github.com/pyrlyn-archive/ketch).

- **`ketch`** — the command line, built with Kotlin/Native for macOS (arm64), Linux (x86_64, arm64) and Windows (x64).
- **Ketch desktop** — one Compose Multiplatform app for macOS, Windows and Linux: Liquid Glass on macOS, a Windows 11 look on Windows, a dark Adwaita-style look on Linux. It runs the native `ketch` and talks to it over a JSON-lines protocol.

Status: early port. What is ported so far is tracked in [plan/README.md](plan/README.md).

## Example

```bash
ketch install owner/repo     # install from a GitHub repository's releases
ketch list                   # installed and available packages
ketch upgrade                # every unpinned package to its latest release
ketch uninstall repo         # remove it again
```

`ketch --help` and `ketch <command> --help` list every option. The command set also includes `update`, `outdated`, `info`, `search`, `pin`, `rollback`, `doctor`, `self`, and others.

Search trims Unicode whitespace. The CLI rejects an empty query, while an empty desktop search browses known packages.

## Documentation

- [Documentation map](docs/Home.md): every note; `docs/` is an Obsidian vault.
- [Building](docs/building.md): toolchain, mise setup and tasks, shared builds, Gradle and packaging, tests.
- [Architecture](docs/architecture.md): modules and how they fit together.
- [Contributing](docs/contributing.md): rules for changes.
- Desktop end-to-end screenshots: `mise run e2e` (see [Building](docs/building.md)).

## Development

### Build from source

Toolchain versions are pinned in [`mise.toml`](mise.toml). Install [mise](https://mise.jdx.dev/), then:

```bash
mise install                 # JDK 21, Gradle, Conan
mise run build               # compile, tests, ktlint, detekt
```

The build also needs the shared packages in the workspace's `packages/` ([details](docs/building.md)). After a successful build:

```bash
./ketch/build/bin/macosArm64/debugExecutable/ketch.kexe --version
mise run desktop             # the Compose desktop app
```

The binary path above is the Kotlin/Native debug executable on macOS arm64. Linux and Windows paths and packaging are in [Building](docs/building.md).

## Releasing

The version has one source: `VERSION` in `ketch-core/src/commonMain/kotlin/ketch/core/Version.kt`.
Bump it through a PR, then run the `release` workflow on `main` with `dry-run` off. It tests,
links and smoke-tests the macOS arm64, Linux x64 and Windows x64 binaries, and creates a draft prerelease
`v<VERSION>` on that main commit with the tarballs, their `.sha256` files and `SHA256SUMS`;
publishing the draft creates the tag. It refuses a version whose tag already exists. The pipeline
(`.github/workflows/ci.yml`, check `pipeline / gate`) runs the linters, then builds and tests Linux,
then macOS and Windows in parallel. It runs on pushes to `main`, on manual dispatches and once per pull
request, when it is opened or marked ready for review; a `/ci` comment runs it again.

## License

No license file is present in this repository. Desktop package metadata records
`GPL-3.0-or-later OR royalty-free OR commercial licence`.

## SonarCloud

CI-based static analysis runs with the organization-provided `SONAR_TOKEN` on
main pushes and same-repository non-Dependabot pull requests. Automatic Analysis
must be disabled before enabling this workflow. Fork PRs are not given the token.
No coverage report is imported; existing test gates remain independent.
Kotlin source is analyzed without claiming native platform test coverage.
