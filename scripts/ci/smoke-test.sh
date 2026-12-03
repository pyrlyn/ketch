#!/usr/bin/env bash
# Run the real check against a stand-in release without touching any linked binary.
set -euo pipefail
cd "$(dirname "$0")/../.."
fixture="$(mktemp -d)"
trap 'rm -rf "$fixture"' EXIT
version_file=ketch-core/src/commonMain/kotlin/ketch/core/Version.kt
bin=ketch/build/bin/test/releaseExecutable/ketch.kexe
mkdir -p "$fixture/scripts/ci" "$fixture/$(dirname "$version_file")" "$fixture/$(dirname "$bin")"
cp scripts/ci/smoke.sh "$fixture/scripts/ci/"
cd "$fixture"
echo 'const val VERSION = "1.2.3"' > "$version_file"
cat > "$bin" <<'SH'
#!/bin/sh
[ "$1" = --version ] || exit 1
echo "$REPLY_TEXT"
SH
chmod +x "$bin"
REPLY_TEXT='ketch 1.2.3 · preview' scripts/ci/smoke.sh test
for wrong in 'ketch 1.2.30 · preview' 'ketch 1.2.3-rc.1' 'other-ketch 1.2.3'; do
    if REPLY_TEXT="$wrong" scripts/ci/smoke.sh test >/dev/null; then
        echo "accepted the wrong version: $wrong" >&2
        exit 1
    fi
done
