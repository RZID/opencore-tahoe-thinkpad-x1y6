#!/bin/zsh
# Install the optional post-install helpers for this EFI:
#   - set_thermal helper (ThinkPad Performance profile)
#   - LaunchAgent for the Performance profile
#   - LaunchAgent for Wi-Fi reconnect after wake
# Run as your normal user, not with sudo.
set -e

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TOOLS="$REPO_ROOT/tools"
AGENTS="$HOME/Library/LaunchAgents"
mkdir -p "$TOOLS" "$AGENTS"

echo "==> Building set_thermal"
/usr/bin/clang -O2 -framework IOKit -framework CoreFoundation \
  "$REPO_ROOT/scripts/set_thermal.c" -o "$TOOLS/set_thermal"
chmod 755 "$TOOLS/set_thermal"

echo "==> Installing LaunchAgents"
for label in org.b00t0x.reyoga-performance org.b00t0x.wifi-reconnect; do
  src="$REPO_ROOT/launchd/$label.plist"
  dst="$AGENTS/$label.plist"
  /usr/bin/sed "s|__REPO_ROOT__|$REPO_ROOT|g" "$src" > "$dst"
  /usr/bin/plutil -lint "$dst" >/dev/null
  /bin/launchctl bootout "gui/$(id -u)" "$dst" 2>/dev/null || true
  /bin/launchctl bootstrap "gui/$(id -u)" "$dst"
  echo "    $label"
done

echo "==> Applying Performance profile now"
"$REPO_ROOT/scripts/reyoga-performance.sh" || true

echo
echo "Done."
echo "  - Wi-Fi auto-reconnect assumes en0; edit scripts/wifi-reconnect.sh if needed."
echo "  - Do not reset NVRAM without a working OpenCore USB."
echo "  - Generate your own SMBIOS before using iServices."
