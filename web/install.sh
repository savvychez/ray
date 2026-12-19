#!/bin/sh
# Installs ray, the daemon that lets the ray app reach cmux on this Mac:
#
#   curl -fsSL https://ray.svv.sh/install.sh | sh
#
# It downloads the prebuilt binary for this machine from the site and puts it
# in ~/.local/bin (or $RAY_INSTALL_DIR). Nothing runs as root.
set -eu

base="${RAY_DL:-__DL_URL__}"
dir="${RAY_INSTALL_DIR:-$HOME/.local/bin}"

os=$(uname -s | tr '[:upper:]' '[:lower:]')
case "$os" in
darwin | linux) ;;
*) echo "ray: unsupported OS: $os" >&2; exit 1 ;;
esac
arch=$(uname -m)
case "$arch" in
x86_64 | amd64) arch=amd64 ;;
arm64 | aarch64) arch=arm64 ;;
*) echo "ray: unsupported CPU: $arch" >&2; exit 1 ;;
esac

url="$base/ray-$os-$arch.gz"
echo "Downloading $url"
mkdir -p "$dir"
tmp="$dir/.ray.download.$$"
trap 'rm -f "$tmp"' EXIT
curl -fsSL "$url" | gunzip >"$tmp"
chmod 755 "$tmp"
mv "$tmp" "$dir/ray"
echo "Installed $("$dir/ray" version 2>/dev/null | head -1) to $dir/ray"

case ":$PATH:" in
*":$dir:"*) run="ray" ;;
*)
	run="$dir/ray"
	echo
	echo "$dir isn't on your PATH. To add it (zsh):"
	echo "  echo 'export PATH=\"$dir:\$PATH\"' >> ~/.zshrc && exec zsh"
	;;
esac
echo
echo "Next: start it from a cmux terminal and scan the QR code with your phone:"
echo "  $run serve"
