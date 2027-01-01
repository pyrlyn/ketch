---
title: Data flow
tags:
  - ketch
  - architecture
---

# Data flow

How the parts of ketch fit together at run time. The module table and the shared libraries are in
[[architecture|Architecture]]; each module's packages are in [[Modules]].

## Components

```mermaid
flowchart LR
    person([Person at a terminal]) --> cli
    user([Person at the desktop app]) --> desktop

    subgraph native["ketch executable (Kotlin/Native)"]
        cli["ketch.cli + ketch.cmd<br/>command tree and commands"]
        ui["ketch.ui<br/>lines, bars, prompts"]
        serve["ketch.serve<br/>JSON-lines server"]
        core["ketch-core<br/>resolve, download, verify,<br/>extract, place, record"]
        cli --> core
        serve --> core
        core -- "report events, questions" --> ui
        core -- "report events, questions" --> serve
    end

    subgraph jvm["Ketch desktop (JVM, Compose)"]
        desktop["screens: glass, fluent,<br/>adwaita, Material 3"]
        store["KetchStore"]
        servecore["ServeCore"]
        desktop --> store --> servecore
    end

    servecore -- "ketch-wire: stdin/stdout,<br/>one JSON object per line" --> serve
    core --> root[("ketch root<br/>~/.ketch")]
    core --> github[("GitHub releases,<br/>registry, plugins")]
```

There is one core and two front ends over it:

- **`ketch-core`** does everything and prints nothing. It reports what happens as
  `ketch.core.report.Event`s to a `Reporter`, and asks a `Decider` when it cannot infer a decision
  (which of several binaries to link, whether to stop a process that holds a file being replaced).
- **The command line** renders those events as status lines and progress bars on the terminal and
  answers the questions with prompts.
- **`ketch serve`** forwards the same events and questions to the desktop app as JSON lines and
  returns each call's result. The desktop app is a JVM program and cannot link a Kotlin/Native
  core, so it runs the native `ketch` as a child process instead. See [[Serve protocol]].

The `ketch-wire` module holds the records and messages of that protocol and is built for both
native and JVM, so both sides compile against the same types.

## A command-line run

`main` in [Main.kt](../ketch/src/nativeMain/kotlin/ketch/cli/Main.kt) does three things: parse the
arguments, build the `Config`, and hand off to a command.

1. `__complete` (shell completion callbacks) and `serve` are read before the parser sees the
   command line, so neither appears in the help, the man pages or the completion scripts.
2. The command tree from `ketchCli()` parses the arguments. Help, usage errors, completion scripts
   and man pages all come from that one declaration.
3. `Config.load` resolves the root, `config.toml` and the environment ([[Configuration]]).
   `completions` without `--install`, `man` and `config create` run without creating the ketch
   root; every other command creates its directories and opens the log first.
4. The command in `ketch.cmd` runs. Commands that change what is installed take the lock for the
   whole batch and write `state.json` once at the end. The listing commands never take the lock
   and never write.
5. A `KetchError` ends the run in one place, which prints it, names the log file and sets the exit
   code.

## The install pipeline

The pipeline in `ketch.core.install` runs these steps for each package:

```mermaid
flowchart LR
    a[resolve manifest] --> b[resolve release] --> c[score and pick an asset] --> d[download]
    d --> e[verify checksum] --> f[extract] --> g[verify trust] --> h[place] --> i[record state]
```

Every step is written against the `Source`, `Platform` and `Extractor` interfaces, so the pipeline
itself holds no GitHub-specific and no operating-system-specific code. The stages the front ends
show (`resolving`, `downloading`, `verifying`, `extracting`, `trusting`, `installing`) are the
`Stage` values in `ketch-wire`.

- **Resolve manifest.** What the user typed becomes a `Manifest` through four tiers, in order: a
  user manifest in `<root>/manifests/<name>.toml`, the fetched package registry, the registry
  compiled into the binary, then inference from the reference itself. Inference is what lets
  `ketch install owner/repo` work for a repository nobody has curated.
- **Resolve release and pick an asset.** The source lists releases; the platform backend scores
  each asset's file name for this machine. `ketch why` runs the same functions, so its
  explanation cannot drift from what an install would do.
- **Download and verify.** One HTTP client serves the process. A download is hashed while it
  streams and held to a size limit, then compared with the checksum the release publishes. When two
  checksum files of a release disagree about the asset, ketch warns and names both files; the first one
  decides.
- **Extract.** The format is detected from the content, never from the file name. Every archive
  member path passes `safeMemberPath`, which refuses absolute paths and `..` components.
- **Verify trust.** A manifest's `trust` table asks for a publisher signature. The verifiers are
  not implemented yet, so a policy that requires one fails and one that warns is reported and
  skipped.
- **Place.** The payload goes into the store as `<root>/store/<name>/<version>`. On macOS and
  Linux binaries are symlinked into `<root>/bin`; on Windows they are copied, because creating a
  symlink needs a privilege most users lack. What a placement replaces is moved aside and only
  thrown away once the whole placement succeeded.
- **Record.** `state.json` is rewritten atomically, and the event is appended to `stats.db`.

Lifecycle hooks from a manifest's `[hooks]` table run only when the manifest comes from the user's
own manifest directory; a registry or built-in manifest never runs a command.

## Sources

A source turns an id into releases and downloadable assets. A reference is written `scheme:id`; a
bare `owner/repo` means GitHub, and a bare word is an alias looked up in the registry.

| Scheme | Implementation | Notes |
| --- | --- | --- |
| `github` | [GitHub.kt](../ketch-core/src/nativeMain/kotlin/ketch/core/source/GitHub.kt) | Works unauthenticated; a token raises the rate limit and unlocks private repositories and, with push access, draft releases |
| `local` | [Local.kt](../ketch-core/src/nativeMain/kotlin/ketch/core/source/Local.kt) | An archive, a bare binary, a symlink to either, or a macOS `.app`; synthesises a single release |
| anything else | [Plugin.kt](../ketch-core/src/nativeMain/kotlin/ketch/core/source/Plugin.kt) | An executable named `ketch-source-<scheme>` in the plugins directory or on `PATH`, which answers subcommands with one JSON document on stdout |

The package registry is a GitHub repository with one folder per package, each holding a
`ketch.toml`. `ketch update` downloads it and replaces the local copy under `<root>/registry`.
On the command line, `install` and `upgrade` refresh it first while `auto_update` is on, which is
the default; a failed refresh is a warning and the copy on disk still serves.

## What is kept on disk

Everything lives under the ketch root ([[Configuration#The ketch root]]). Two files record what
ketch did:

- **`state.json`** is the only durable record of what is installed now. It is staged next to the
  real file and renamed, so an interrupted write never leaves a half-written file.
- **`stats.db`** is an append-only SQLite history of installs, upgrades, rollbacks and
  uninstalls. Writing it is best effort: losing it costs history, never packages.

`ketch.lock` is a different thing: a file the user commits, written by `ketch lock` from what is
installed and applied on another machine by `ketch sync`. The tag it records is reproducible
everywhere; the asset and its hash only on the same target, so `sync` re-selects the asset on
another target and verifies against the source's own checksum.

## Untrusted input

Everything a release, an archive, a manifest, a registry or a plugin contains is treated as
untrusted. Besides the archive path guard and the checksum check, text that ketch did not write
itself (asset names, release notes, registry entries, plugin output) is stripped of escape
sequences and bidi overrides before it reaches the terminal, and the desktop app treats each line
its child process writes as untrusted too.
