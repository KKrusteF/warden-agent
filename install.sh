#!/bin/sh
# Installs or upgrades warden-agent on this machine (Linux with systemd, x86_64 or arm64):
#
#   curl -fsSL https://raw.githubusercontent.com/KKrusteF/warden-agent/main/install.sh | sudo sh
#
# Arguments go to `warden-agent install`:   ... | sudo sh -s -- --bind 100.64.0.1:9123
# A release other than the latest:          ... | sudo WARDEN_AGENT_VERSION=v0.2.0 sh
set -eu

RELEASES=https://github.com/KKrusteF/warden-agent/releases

fail() {
    echo "warden-agent: $*" >&2
    exit 1
}

[ "$(uname -s)" = Linux ] || fail "this is for Linux"
[ "$(id -u)" = 0 ] || fail "run it as root: curl -fsSL https://raw.githubusercontent.com/KKrusteF/warden-agent/main/install.sh | sudo sh"
[ -d /run/systemd/system ] || fail "this machine doesn't run systemd"
case "$(uname -m)" in
    x86_64 | amd64) ARCH=x86_64 ;;
    aarch64 | arm64) ARCH=aarch64 ;;
    *) fail "there is no build for $(uname -m)" ;;
esac
command -v curl > /dev/null || fail "it needs curl"
command -v sha256sum > /dev/null || fail "it needs sha256sum (coreutils)"

if [ -n "${WARDEN_AGENT_VERSION:-}" ]; then
    URL="$RELEASES/download/$WARDEN_AGENT_VERSION/warden-agent-linux-$ARCH"
else
    URL="$RELEASES/latest/download/warden-agent-linux-$ARCH"
fi

DIR=$(mktemp -d)
trap 'rm -rf "$DIR"' EXIT INT TERM
echo "downloading $URL"
curl -fsSL --retry 3 -o "$DIR/warden-agent" "$URL" || fail "can't download $URL"
curl -fsSL --retry 3 -o "$DIR/warden-agent.sha256" "$URL.sha256" || fail "can't download its checksum"
EXPECTED=$(cut -d ' ' -f 1 < "$DIR/warden-agent.sha256")
ACTUAL=$(sha256sum "$DIR/warden-agent" | cut -d ' ' -f 1)
[ -n "$EXPECTED" ] && [ "$EXPECTED" = "$ACTUAL" ] || fail "the download's SHA-256 doesn't match the release"
chmod 755 "$DIR/warden-agent"
"$DIR/warden-agent" version > /dev/null 2>&1 || fail "the download doesn't run from $DIR (mounted noexec? set TMPDIR)"

# It copies itself to /usr/local/bin and sets up the service.
"$DIR/warden-agent" install "$@"
