# Review notes (Dec 27)

Third review pass over `main` at `fed1586`. Scope: what merged since Dec 24 (the pkg payload link guard in
`extract/macos/Macos.kt`, the Obsidian docs, the CI moves), then the parts of `ketch-core` that handle untrusted
input: `extract/` (tar, zip, compressed files, links, budget, member paths), `source/ChecksumFiles.kt` and
`source/GitHub.kt` (checksum discovery and merging, release lookup), `http/Http.kt`, `state/Lock.kt`,
`model/Version.kt` and `model/Glob.kt`, plus the desktop app's `core/ServeCore.kt` client of `ketch serve`. The
files the open backup pull requests #34–#37 change were left alone. The one bug found is fixed in a separate pull
request (archives that list their root as `./`). These notes are not bugs; each is worth a decision.

The note lives under `plan/` because notes under `docs/` must be linked from `docs/Home.md`, and this one is a review
record, not documentation.

## 1. `Version` equality disagrees with its ordering

`ketch-core/src/commonMain/kotlin/ketch/core/model/Version.kt:35` compares with a leading `v` stripped, so
`v1.2.0` and `1.2.0` compare as `0`, while `equals` (`:46`) compares the raw text and calls them different. That
breaks the `Comparable` contract: a `sortedSetOf`/`TreeMap` keyed by `Version` keeps one of the two and drops the
other, while a `HashSet` keeps both. Nothing in the tree relies on either today as far as this pass saw, but the next
caller will not expect it. Suggest making `equals`/`hashCode` use the same normalised text, or documenting that
`compareTo == 0` does not imply equality and keeping `Version` out of sorted collections.

## 2. Conflicting checksum lists: first file wins, silently

`ketch-core/src/nativeMain/kotlin/ketch/core/source/GitHub.kt:209` (`merge`) uses `getOrPut`, so when two aggregate
checksum files (or an aggregate and the API digest) disagree about one asset, whichever was read first wins.
`parseChecksumFile` drops a name that one file lists twice with different hashes, which is the safer reading. The
current behaviour still fails closed (the download is checked against one of the two hashes), but the error a user
then sees is a plain checksum mismatch rather than "the release publishes two different checksums". Suggest
recording conflicts across files the same way and reporting them by name.

## 3. A symlink member that replaces an earlier file fails the extraction

`ketch-core/src/nativeMain/kotlin/ketch/core/extract/Links.kt:129`: deferred symlinks are created with a plain
`symlink`, so if the archive first holds a regular file `bin/tool` and later a symlink `bin/tool` (an appended tar,
`tar -r`), the link creation fails with "file exists" and the whole install fails. tar's own rule is that the later
member wins. Rare in releases; if it should be supported, remove a non-directory at the link's path before
creating the link (the same `ensureParent` treatment regular members get).

## 4. Cancel handlers outlive their call

`desktop/src/main/kotlin/ketch/desktop/core/ServeCore.kt:102` registers `cancel.onCancel { send(Cancel(id)) }` and
never removes it, and `CancelToken` (`core/Core.kt:65`) keeps every handler until it is cancelled. With one token
per operation that is harmless. If a screen ever reuses a token across calls, each finished call leaves a handler
that sends a stale `Cancel` for an id the child no longer knows. Suggest letting `onCancel` return a handle that
`call` disposes in its `finally`.

## 5. Tests worth adding

- A tar with an appended duplicate member (file then file) to pin the "later member wins" behaviour of
  `unpackMember`, which removes the existing file first.
- A zip whose member names use `\` (archives written on Windows by some tools): today `safeMemberPath` refuses
  them outright, which is safe; a test would document that this is the intended answer and not an accident.

## Decisions

Added with the changes for issue #54:

1. The order keeps treating `v1.2.0` and `1.2.0` as a tie and equality keeps comparing the text, because equality
   decides which tag and which directory in the store a version names. `Version`'s documentation says so and a test
   pins it.
2. The first hash still decides. When another file gives the asset being installed a different one, ketch warns and
   names the asset and both files. Refusing such an install is not decided here.
3. Refused, with a message that names the link, on every system and in either order. Links wait until every other
   member is on disk, so "the later member wins" cannot be told from "the earlier one" at that point.
4. `onCancel` returns a handle, and `call` closes it.
5. Both tests exist.
