#!/bin/bash
#
# clean_all.sh - cleans BM2600Pad build objects, kernel images, and circle-stdlib.
#

set -e

SRC_DIR=$(cd "$(dirname "$0")" && pwd)
CIRCLE_STDLIB=$SRC_DIR/third_party/circle-stdlib
CIRCLE_HOME=$CIRCLE_STDLIB/libs/circle

cd "$SRC_DIR"
rm -rf build/a2600 build/sdcard
rm -f kernel_2712.img kernel_2712.elf kernel_2712.lst kernel_2712.map
find src -name '*.o' -o -name '*.d' | xargs -r rm -f

if [ -f "$CIRCLE_STDLIB/Makefile" ]
then
    make -C "$CIRCLE_STDLIB" clean >/dev/null 2>&1 || true
    make -C "$CIRCLE_STDLIB" mrproper >/dev/null 2>&1 || true
fi
if [ -f "$CIRCLE_HOME/Rules.mk" ]
then
    make -C "$CIRCLE_HOME/addon/fatfs" clean >/dev/null 2>&1 || true
fi

echo "Cleaned BM2600Pad build tree."
