#!/bin/sh
# Install the ketch command line from its GitHub releases, on Apple Silicon macOS and x86-64 Linux.
#
# It downloads one release archive, checks it against the release's SHA256SUMS, and runs `ketch self install` from it.
# That command fetches the same release again, verifies it itself and puts ketch into its own store, so upgrading and
# uninstalling work as for any package. Nothing else is written outside a temporary directory.
set -eu

usage() {
    cat <<'EOF'
Install the ketch command line from its GitHub releases.

Usage: install.sh [--version VERSION] [--link-dir DIR]

  --version VERSION  Install this release, such as 0.0.4. Default: the newest one, prereleases included.
  --link-dir DIR     Also place a link to ketch in DIR, for a directory that is already on PATH.
  -h, --help         Print this help.

KETCH_ROOT moves ketch's own directory away from ~/.ketch.
EOF
}

REPO=pyrlyn/ketch

fail() {
    echo "install.sh: $*" >&2
    exit 1
}

need() {
    command -v "$1" >/dev/null 2>&1 || fail "$1 is needed and was not found"
}

fetch() {
    curl --proto '=https' --tlsv1.2 -fsSL "$1" -o "$2"
}

# The release's name for this machine, or a failure that says what ketch is published for.
target() {
    os=$(uname -s)
    arch=$(uname -m)
    # A shell under Rosetta calls an Apple Silicon Mac x86_64.
    if [ "$os" = Darwin ] && [ "$(sysctl -n sysctl.proc_translated 2>/dev/null || true)" = 1 ]; then arch=arm64; fi
    case "$os/$arch" in
        Darwin/arm64) echo aarch64-apple-darwin ;;
        Linux/x86_64) echo x86_64-unknown-linux-gnu ;;
        *) fail "no ketch binary is published for $os $arch; there are ones for Apple Silicon macOS and x86-64 Linux" ;;
    esac
}

sha256() {
    if command -v sha256sum >/dev/null 2>&1; then
        sha256sum "$1"
    else
        shasum -a 256 "$1"
    fi | cut -d ' ' -f 1
}

# The newest release's tag. `releases/latest` never answers with a prerelease, and ketch has only those so far. Tags of
# other things this repository releases do not start with `v` and a digit.
newest_tag() {
    fetch "https://api.github.com/repos/$REPO/releases?per_page=30" "$work/releases.json" ||
        fail "could not ask GitHub for the newest release; name one with --version"
    tr ',' '\n' <"$work/releases.json" | sed -n 's/^.*"tag_name": *"\(v[0-9][^"]*\)".*$/\1/p' | head -n 1
}

# In a function called on the last line, so a script cut off on its way through a pipe does nothing.
main() {
    version=
    link_dir=
    while [ $# -gt 0 ]; do
        case "$1" in
            --version | --link-dir)
                [ $# -ge 2 ] && [ -n "$2" ] || fail "$1 needs a value"
                if [ "$1" = --version ]; then version=$2; else link_dir=$2; fi
                shift 2
                ;;
            -h | --help)
                usage
                exit 0
                ;;
            *) fail "unknown argument $1; see --help" ;;
        esac
    done

    need curl
    need tar
    command -v sha256sum >/dev/null 2>&1 || need shasum
    triple=$(target)

    work=$(mktemp -d)
    trap 'rm -rf "$work"' EXIT
    trap 'exit 130' INT
    trap 'exit 143' TERM

    if [ -n "$version" ]; then tag=v${version#v}; else tag=$(newest_tag); fi
    # The tag goes into a URL and a path, and may come from the network.
    case "$tag" in
        '') fail "GitHub names no ketch release; name one with --version" ;;
        *[!0-9A-Za-z.+-]*) fail "not a version: $tag" ;;
    esac

    name=ketch-$tag-$triple
    base=https://github.com/$REPO/releases/download/$tag
    echo "downloading ketch $tag for $triple"
    fetch "$base/SHA256SUMS" "$work/SHA256SUMS" || fail "could not download the checksums of $tag"
    fetch "$base/$name.tar.gz" "$work/$name.tar.gz" || fail "could not download $name.tar.gz"

    # `<hash>  <name>`, or `<hash> *<name>` from a Windows runner.
    expected=$(awk -v name="$name.tar.gz" '{ sub(/^\*/, "", $2) } $2 == name { print $1 }' "$work/SHA256SUMS")
    [ -n "$expected" ] || fail "$tag publishes no checksum for $name.tar.gz"
    actual=$(sha256 "$work/$name.tar.gz")
    [ "$expected" = "$actual" ] || fail "checksum mismatch for $name.tar.gz: expected $expected, got $actual"

    tar -xzf "$work/$name.tar.gz" -C "$work" "$name/ketch" || fail "$name.tar.gz holds no ketch"
    "$work/$name/ketch" --version || fail "the downloaded ketch does not run on this machine"
    if [ -n "$link_dir" ]; then
        "$work/$name/ketch" self install --link-dir "$link_dir"
    else
        "$work/$name/ketch" self install
    fi

    root=${KETCH_ROOT:-$HOME/.ketch}
    case ":$PATH:" in
        *":$root/bin:"*) ;;
        *) echo "to put ketch on PATH, run: $root/bin/ketch path install" ;;
    esac
}

main "$@"
