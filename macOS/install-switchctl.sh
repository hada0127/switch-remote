#!/bin/bash
# Install the release switchctl on the internal disk with a stable Developer ID signature.
# Callers (acnh-bot) run it from ~/.local/libexec, so a missing or slow DATA volume or an
# ad-hoc cdhash change never sends them through a sandbox/TCC approval prompt.
set -euo pipefail
cd "$(dirname "$0")"
export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"
swift build -c release --product switchctl
src="$(swift build -c release --show-bin-path)/switchctl"
dest="$HOME/.local/libexec/switchctl"
identity="${CODE_SIGN_IDENTITY:-Developer ID Application: eunkyu lee (WBL49792F2)}"
mkdir -p "$(dirname "$dest")"
cp "$src" "$dest.new"
codesign --force --sign "$identity" --identifier net.tarucy.switchctl --timestamp "$dest.new"
mv "$dest.new" "$dest"
codesign --verify --strict "$dest"
printf 'Installed: %s\n' "$dest"
