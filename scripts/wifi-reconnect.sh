#!/bin/zsh
# Reconnect Wi-Fi after wake. Runs from a LaunchAgent every 30 seconds.
# Change WIFI_IFACE if the Wi-Fi interface is not en0.
WIFI_IFACE="${WIFI_IFACE:-en0}"

if /sbin/ifconfig "$WIFI_IFACE" 2>/dev/null | /usr/bin/grep -q 'inet '; then
  /usr/bin/logger -t wifi-reconnect "$WIFI_IFACE already connected"
  exit 0
fi

/usr/sbin/networksetup -setairportpower "$WIFI_IFACE" off
/bin/sleep 1
/usr/sbin/networksetup -setairportpower "$WIFI_IFACE" on
/bin/sleep 8

if /sbin/ifconfig "$WIFI_IFACE" 2>/dev/null | /usr/bin/grep -q 'inet '; then
  /usr/bin/logger -t wifi-reconnect "reconnected after toggle"
  exit 0
fi

/usr/sbin/networksetup -setairportpower "$WIFI_IFACE" off
/bin/sleep 1
/usr/sbin/networksetup -setairportpower "$WIFI_IFACE" on
/usr/bin/logger -t wifi-reconnect "retried toggle"
