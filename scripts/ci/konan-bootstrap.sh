#!/usr/bin/env bash
# Warm the Kotlin/Native toolchain by linking a tiny program in scripts/ci/konan-bootstrap.
# Pass the Gradle task names, e.g. linkDebugExecutableLinuxX64 linkDebugExecutableLinuxArm64.
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$root"
KOTLIN_VERSION="$(sed -nE 's/^kotlin = "([^"]+)"$/\1/p' gradle/libs.versions.toml)"
export KOTLIN_VERSION
if [ -z "$KOTLIN_VERSION" ]; then
  echo "could not read kotlin version from gradle/libs.versions.toml" >&2
  exit 1
fi
if [ "$#" -eq 0 ]; then
  echo "usage: $0 linkDebugExecutable<Target> [linkDebugExecutable<Target>...]" >&2
  exit 2
fi
exec ./gradlew -p scripts/ci/konan-bootstrap --console=plain "$@"
