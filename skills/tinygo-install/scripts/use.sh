#!/usr/bin/env bash
set -euo pipefail

if [ $# -ne 1 ]; then
	echo "usage: $0 <version>   for example: $0 0.40.0" >&2
	exit 2
fi

version="${1#v}"
root="${TINYGO_HOME:-$HOME/.local/share/tinygo}"

case "$(uname -m)" in
x86_64) arch=amd64 ;;
aarch64 | arm64) arch=arm64 ;;
armv7l) arch=arm ;;
*)
	echo "unsupported architecture: $(uname -m)" >&2
	exit 1
	;;
esac

if [ "$(uname -s)" != "Linux" ]; then
	echo "this script supports Linux only. On macOS use Homebrew." >&2
	exit 1
fi

dest="$root/$version"
if [ ! -x "$dest/bin/tinygo" ]; then
	url="https://github.com/tinygo-org/tinygo/releases/download/v$version/tinygo$version.linux-$arch.tar.gz"
	tmp="$(mktemp -d)"
	trap 'rm -rf "$tmp"' EXIT
	echo "downloading $url"
	curl -fsSL "$url" -o "$tmp/tinygo.tar.gz"
	mkdir -p "$tmp/x"
	tar -xzf "$tmp/tinygo.tar.gz" -C "$tmp/x"
	mkdir -p "$root"
	mv "$tmp/x/tinygo" "$dest"
fi

ln -sfn "$dest" "$root/current"
echo "using $("$root/current/bin/tinygo" version)"

case ":$PATH:" in
*":$root/current/bin:"*) ;;
*) echo "add to PATH: export PATH=\"$root/current/bin:\$PATH\"" ;;
esac
