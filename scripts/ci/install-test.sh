#!/usr/bin/env bash
# Run install.sh against a stand-in release. `curl` and `uname` are stubs, so nothing reaches the network or HOME.
set -euo pipefail
cd "$(dirname "$0")/../.."
script="$PWD/install.sh"
fixture="$(mktemp -d)"
trap 'rm -rf "$fixture"' EXIT
mkdir -p "$fixture/stubs" "$fixture/web" "$fixture/tmp"

# Answers from $fixture/web, a file per URL with every "/" as "_", and writes each URL down.
cat > "$fixture/stubs/curl" <<'SH'
#!/bin/sh
while [ $# -gt 0 ]; do
    case "$1" in
        -o) out=$2; shift ;;
        https://*) url=$1 ;;
    esac
    shift
done
echo "$url" >> "$FIXTURE/requests"
file="$FIXTURE/web/$(echo "$url" | tr / _)"
[ -f "$file" ] || exit 22
cp "$file" "$out"
SH
cat > "$fixture/stubs/uname" <<'SH'
#!/bin/sh
case "$1" in -s) echo "$FAKE_OS" ;; -m) echo "$FAKE_ARCH" ;; esac
SH
# Only a macOS shell under Rosetta answers 1.
cat > "$fixture/stubs/sysctl" <<'SH'
#!/bin/sh
echo "${FAKE_TRANSLATED:-0}"
SH
chmod +x "$fixture/stubs/"*

url_file() { echo "$fixture/web/$(echo "$1" | tr / _)"; }
downloads=https://github.com/pyrlyn/ketch/releases/download

# A release whose ketch writes down how it was called.
publish() {
    local tag="$1" name="ketch-$1-$2"
    mkdir -p "$fixture/stage/$name"
    # shellcheck disable=SC2016 # the stand-in expands these, not this script
    printf '#!/bin/sh\necho "%s $*" >> "$FIXTURE/calls"\n' "$tag" > "$fixture/stage/$name/ketch"
    chmod +x "$fixture/stage/$name/ketch"
    tar -C "$fixture/stage" -czf "$(url_file "$downloads/$tag/$name.tar.gz")" "$name"
    local sum
    sum="$( (sha256sum "$(url_file "$downloads/$tag/$name.tar.gz")" 2>/dev/null || shasum -a 256 "$(url_file "$downloads/$tag/$name.tar.gz")") | cut -d ' ' -f 1)"
    echo "$sum ${3:- }$name.tar.gz" >> "$(url_file "$downloads/$tag/SHA256SUMS")"
}
publish v1.2.3 x86_64-unknown-linux-gnu
publish v1.2.3 aarch64-apple-darwin '*'
publish v1.2.4-rc.1 x86_64-unknown-linux-gnu
printf '%s' '[{"url":"x","tag_name":"desktop-v9.0.0","draft":false},{"tag_name": "v1.2.4-rc.1","prerelease":true},{"tag_name":"v1.2.3"}]' \
    > "$(url_file 'https://api.github.com/repos/pyrlyn/ketch/releases?per_page=30')"

export FIXTURE="$fixture" HOME="$fixture/home" TMPDIR="$fixture/tmp"
unset KETCH_ROOT
FAKE_OS=Linux
FAKE_ARCH=x86_64
run() {
    rm -f "$fixture/calls" "$fixture/requests"
    touch "$fixture/calls" "$fixture/requests"
    status=0
    out="$(FAKE_OS="$FAKE_OS" FAKE_ARCH="$FAKE_ARCH" PATH="$fixture/stubs:$PATH" sh "$script" "$@" 2>&1)" || status=$?
    [ -z "$(ls -A "$fixture/tmp")" ] || die "left files behind"
}
die() { echo "FAILED: $case: $1"; echo "status $status, output:"; echo "$out"; echo "calls:"; cat "$fixture/calls"; exit 1; } >&2
succeeds() { [ "$status" = 0 ] || die "expected success"; }
refuses() {
    [ "$status" != 0 ] || die "expected a failure"
    case "$out" in *"$1"*) ;; *) die "expected '$1' in the output" ;; esac
    if grep -q 'self install' "$fixture/calls"; then die "installed anyway"; fi
}
called() { grep -qxF "$1" "$fixture/calls" || die "expected the call '$1'"; }

case="the newest release, prerelease included, another product's tag passed over"
run
succeeds
called 'v1.2.4-rc.1 self install'
case "$out" in *"$HOME/.ketch/bin/ketch path install"*) ;; *) die "no word about PATH" ;; esac

case="a version with and without v"
for version in 1.2.3 v1.2.3; do
    run --version "$version"
    succeeds
    called 'v1.2.3 self install'
done
if grep -q api.github.com "$fixture/requests"; then die "asked for the newest release"; fi

case="a link directory with a space"
run --version 1.2.3 --link-dir "$fixture/my bin"
succeeds
called "v1.2.3 self install --link-dir $fixture/my bin"

case="a root already on PATH"
KETCH_ROOT="$fixture/root" PATH="$PATH:$fixture/root/bin" run --version 1.2.3
succeeds
case "$out" in *"path install"*) die "asked to change PATH" ;; esac

case="Apple Silicon, also under Rosetta"
FAKE_OS=Darwin FAKE_ARCH=arm64 run --version 1.2.3
succeeds
called 'v1.2.3 self install'
FAKE_OS=Darwin FAKE_ARCH=x86_64 FAKE_TRANSLATED=1 run --version 1.2.3
succeeds

case="machines without a binary"
for machine in Linux/aarch64 Darwin/x86_64 FreeBSD/amd64; do
    FAKE_OS="${machine%/*}" FAKE_ARCH="${machine#*/}" run --version 1.2.3
    refuses "no ketch binary is published for ${machine%/*} ${machine#*/}"
    [ ! -s "$fixture/requests" ] || die "downloaded something"
done

case="a release that does not exist"
run --version 9.9.9
refuses 'could not download the checksums of v9.9.9'

case="a version that is none"
run --version '1.2.3/../../evil'
refuses 'not a version'

case="bad arguments"
run --version
refuses '--version needs a value'
run --prefix /usr
refuses 'unknown argument --prefix'

case="an archive that is not the published one"
archive="$(url_file "$downloads/v1.2.3/ketch-v1.2.3-x86_64-unknown-linux-gnu.tar.gz")"
echo tampered >> "$archive"
run --version 1.2.3
refuses 'checksum mismatch'
[ ! -s "$fixture/calls" ] || die "ran the archive's ketch"

case="a checksum file that does not name the archive"
echo "$(printf '0%.0s' {1..64})  ketch-v1.2.3-x86_64-unknown-linux-gnu.tar.gz.old" > "$(url_file "$downloads/v1.2.3/SHA256SUMS")"
run --version 1.2.3
refuses 'publishes no checksum'

case="a script cut off on its way"
status=0
out="$(head -c "$(($(wc -c < "$script") - 12))" "$script" | FAKE_OS=Linux FAKE_ARCH=x86_64 PATH="$fixture/stubs:$PATH" sh 2>&1)" || status=$?
[ -z "$out" ] || die "did something"

echo "install.sh: all cases passed"
