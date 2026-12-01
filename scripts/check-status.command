#!/bin/zsh
# Print the current WhateverXe/ReYoga/Wi-Fi status. Double-click in Finder.
set -e
cd "$(dirname "$0")/.."
python3 scripts/check-status.py
echo
read -k 1 "?Press any key to close..."
