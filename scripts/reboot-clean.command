#!/bin/zsh
# Close terminal/OpenCode sessions and reboot cleanly.
# Save your work first. Docker/VM/Chrome should be quit manually.
set -e

echo "This will quit iTerm/OpenCode and the user login shells, then reboot."
read -k 1 "?Press any key to continue..."

osascript <<'APPLESCRIPT'
do shell script "U=$(stat -f%Su /dev/console); /usr/bin/pkill -TERM -u \"$U\" -f 'iTerm2|iTermServer|opencode|opencode-pty' 2>/dev/null || true; /bin/sleep 2; /usr/bin/pkill -TERM -u \"$U\" -f '/bin/zsh' 2>/dev/null || true; /bin/sleep 2; /sbin/shutdown -r now" with administrator privileges
APPLESCRIPT
