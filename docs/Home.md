---
title: ketch documentation
tags:
  - ketch
  - moc
---

# ketch documentation

ketch installs command-line tools and apps straight from GitHub releases. This repository is its
Kotlin implementation: the core and the `ketch` command line on Kotlin/Native, and one Compose
Multiplatform desktop app.

## Start here

- [Release status and installation](Status.md): current preview release and prebuilt installation methods.
- [[Overview]]: what ketch is, what works today and what is still open.
- [[Usage]]: the command line, the desktop app and where a package comes from.
- [[Configuration]]: the ketch root, `config.toml` and the environment variables.
- [[remaining-work|Remaining work]]: what is still open, by priority.

## How it is built

- [[architecture|Architecture]]: the modules in one table, how the core reports progress, the
  shared libraries.
- [[Data flow]]: the components, the install pipeline, package resolution and what is kept on disk.
- [[Modules]]: each Gradle module and the packages inside it, with entry points.
- [[Serve protocol]]: the JSON-lines protocol between `ketch serve` and the desktop app.

## Working on it

- [[building|Building]]: toolchain, shared builds, mise tasks, tests.
- [[CI]]: the pipeline on every push and pull request, and the release workflow.
- [[contributing|Contributing]]: the rules for a change, in short.

## Root files

These stay plain Markdown outside the vault's notes:

- [README.md](../README.md): quick start and releasing.
- [AGENTS.md](../AGENTS.md): the full rules, the design sources and where things are.
- [toolchain.md](../toolchain.md): every program and library the build uses, and why.
- [plan/README.md](../plan/README.md): the port map and the decisions taken during the port; one
  folder per task beside it.
- [roadmap.md](../roadmap.md): approved work that is not a task yet.
- [ideas.md](../ideas.md): ideas not approved yet.

## Other documents in the tree

- [desktop/contract/README.md](../desktop/contract/README.md): the contract scenarios a fake core
  replays in the desktop app's tests.
- [desktop/design/README.md](../desktop/design/README.md): the design tokens the app reads.
- [brand/README.md](../brand/README.md): the logo files, colours and usage.
- [ketch-core/fixtures/rust/MANIFESTS.md](../ketch-core/fixtures/rust/MANIFESTS.md) and
  [REGISTRY.md](../ketch-core/fixtures/rust/REGISTRY.md): the manifest and registry references,
  kept as test fixtures copied from the Rust tree. The tests read their examples, so they are not
  edited here.
