#!/bin/zsh
# Re-apply the ThinkPad Performance thermal profile (SmartFanMode=3).
# Used by org.b00t0x.reyoga-performance at login and every 5 minutes.
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TOOL="$REPO_ROOT/tools/set_thermal"

for i in {1..90}; do
  if /usr/sbin/ioreg -r -c ThinkVPC -l -w0 2>/dev/null | /usr/bin/grep -q '"DYTC"'; then
    if "$TOOL" 3 >/dev/null 2>&1; then
      /usr/bin/logger -t reyoga-performance "SmartFanMode=3 applied"
      exit 0
    fi
  fi
  /bin/sleep 2
done

/usr/bin/logger -t reyoga-performance "failed to apply SmartFanMode=3"
exit 1
