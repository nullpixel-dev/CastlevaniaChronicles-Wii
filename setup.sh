#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-only
# Translates the game's program from your own disc. Run once:  sh setup.sh "/path/to/Castlevania Chronicles (USA).bin"
set -e
[ $# = 1 ] || { echo 'usage: sh setup.sh "/path/to/the disc.bin"'; exit 1; }
[ -f "$1" ] || { echo "not there: $1"; exit 1; }
D="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
cd "$(dirname "$0")"
echo "Translating the game's program"
python3 tools/setup.py "$D" work
echo "Ready. Now run: make"
