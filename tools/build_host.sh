#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-only
# The game with no window, for a computer (after setup.sh):  sh tools/build_host.sh OUT
# OUT disc.bin --frames 3000 --shots 100 folder --wav sound.wav     (port/headless_psx.cpp has the rest)
set -e
b=build/host; mkdir -p $b
for f in work/gen/*.cpp; do o=$b/$(basename $f .cpp).o; [ $o -nt $f ] || echo "$f $o"; done | xargs -P2 -L1 sh -c '[ -z "$0" ] || [ "$0" = sh ] || ${CXX:-g++} -std=gnu++20 -O1 -fno-strict-aliasing -w -Iruntime -c $0 -o $1'
for f in machine/psx*.cpp port/headless_psx.cpp port/interp_mips.cpp; do ${CXX:-g++} -std=gnu++20 -O2 -w -c $f -o $b/$(basename $f .cpp).o; done
${CXX:-g++} $b/*.o -o "$1"
