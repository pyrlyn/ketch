#!/usr/bin/env bash
# Check that the release CLI reports VERSION from ketch-core.
# Usage: smoke.sh <target> [exe]
#   target: linuxX64, macosArm64, mingwX64
#   exe:    kexe (default) or exe on Windows
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$root"
target="${1:?usage: $0 <target> [exe]}"
exe="${2:-kexe}"
version="$(sed -nE 's/^const val VERSION = "([^"]+)"$/\1/p' ketch-core/src/commonMain/kotlin/ketch/core/Version.kt)"
if [ -z "$version" ]; then
  echo "could not read VERSION from ketch-core/src/commonMain/kotlin/ketch/core/Version.kt" >&2
  exit 1
fi
bin="ketch/build/bin/${target}/releaseExecutable/ketch.${exe}"
out="$("$bin" --version)"
echo "$out"
# The channel follows a middle dot. A prefix match would also accept a different patch or prerelease.
reported="${out%$'\r'}"
[[ "${reported%% · *}" == "ketch $version" ]] || { echo "::error::--version does not report $version"; exit 1; }
