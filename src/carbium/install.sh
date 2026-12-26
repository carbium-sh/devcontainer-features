#!/bin/sh
# Installs carbium from the cli-v<version> release of carbium-sh/carbium-js to /usr/local/bin. The binary must match its
# one line in the release's SHA256SUMS and print its own version before it is installed.
#
# VERSION  0.2.8, v0.2.8, cli-v0.2.8, or latest (the latest carbium on npm)
set -eu

fail() {
	printf 'carbium: %s\n' "$*" >&2
	exit 1
}
get() { curl --proto '=https' --tlsv1.2 -fsSL --retry 3 -o "$2" "$1"; }

[ "$(id -u)" = 0 ] || fail "this script must run as root"
case $(uname -m) in
x86_64 | amd64) arch=x64 ;;
aarch64 | arm64) arch=arm64 ;;
*) fail "no carbium binary for $(uname -m)" ;;
esac
case $(ldd --version 2>&1 || :) in *musl*) libc=-musl ;; *) libc='' ;; esac
asset=carbium-linux-$arch$libc

if [ -n "$libc" ] && command -v apk >/dev/null 2>&1; then
	apk add --no-cache ca-certificates curl libgcc libstdc++
elif ! command -v curl >/dev/null 2>&1 || [ ! -e /etc/ssl/certs/ca-certificates.crt ]; then
	if command -v apt-get >/dev/null 2>&1; then
		apt-get update
		DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends ca-certificates curl
		rm -rf /var/lib/apt/lists/*
	fi
fi
command -v curl >/dev/null 2>&1 || fail "this image needs curl"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 1' HUP INT PIPE TERM

v=${VERSION:-latest}
if [ "$v" = latest ]; then
	get https://registry.npmjs.org/-/package/carbium/dist-tags "$tmp/tags" ||
		fail "cannot read the latest version from registry.npmjs.org; set the version option"
	v=$(sed -n 's/.*"latest" *: *"\([^"]*\)".*/\1/p' "$tmp/tags")
fi
v=${v#cli-v}
v=${v#v}
case $v in '' | *[!0-9A-Za-z.-]*) fail "not a version: '$(printf '%s' "$v" | LC_ALL=C tr -c ' -~' '?')'" ;; esac
printf '%s\n' "$v" | grep -Eqx '[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.]+)?' || fail "not a version: $v"

url=https://github.com/carbium-sh/carbium-js/releases/download/cli-v$v
echo "installing carbium $v ($asset) from $url"
get "$url/SHA256SUMS" "$tmp/SHA256SUMS" || fail "cannot download $url/SHA256SUMS"
grep -E "^[0-9a-f]{64} [ *]$asset\$" "$tmp/SHA256SUMS" >"$tmp/sum" || :
[ "$(grep -c . "$tmp/sum")" = 1 ] || fail "SHA256SUMS of $v has no single valid line for $asset"
get "$url/$asset" "$tmp/$asset" || fail "cannot download $url/$asset"
(cd "$tmp" && sha256sum -c sum) || fail "checksum mismatch for $asset"
chmod 755 "$tmp/$asset"
ran=$("$tmp/$asset" --version </dev/null 2>&1) ||
	fail "the downloaded binary does not run here: $(printf '%s\n' "$ran" | head -n 1)"
[ "$ran" = "$v" ] || fail "the downloaded binary reports '$ran', not $v"
mkdir -p /usr/local/bin
mv -f "$tmp/$asset" /usr/local/bin/carbium
echo "installed /usr/local/bin/carbium"
