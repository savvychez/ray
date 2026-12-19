#!/bin/sh
# Adds the ray daemon to web/dist for download from the site: gzipped
# binaries under dl/ and install.sh, which picks the right one. Run after
# web/build.sh. The download base defaults to the published site; override
# with RAY_DL=https://…/dl.
set -eu
cd "$(dirname "$0")/.."
out=web/dist
mkdir -p "$out/dl"
for target in darwin/arm64 darwin/amd64 linux/amd64 linux/arm64; do
	os=${target%/*}
	arch=${target#*/}
	bin="$out/dl/ray-$os-$arch"
	GOOS=$os GOARCH=$arch CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o "$bin" ./cmd/ray
	gzip -9 -f "$bin"
done
sed "s#__DL_URL__#${RAY_DL:-https://ray.svv.sh/dl}#" web/install.sh >"$out/install.sh"
echo "built $out/dl ($(du -ch "$out"/dl/*.gz | tail -1 | cut -f1)) and $out/install.sh"
