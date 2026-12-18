#!/bin/bash
#
# make_all.sh - builds circle-stdlib (Circle + newlib + fatfs) and the
# BM2600Pad bare-metal Atari 2600 kernel for Raspberry Pi 5 (kernel_2712.img).
#
#   ./make_all.sh [pi5] [--skip-patches]
#

set -e

SRC_DIR=$(cd "$(dirname "$0")" && pwd)
CIRCLE_STDLIB=$SRC_DIR/third_party/circle-stdlib
CIRCLE_HOME=$CIRCLE_STDLIB/libs/circle

SKIP_PATCHES=0

for arg in "$@"
do
    case "$arg" in
        pi5) ;;
        --skip-patches) SKIP_PATCHES=1 ;;
        *) echo "Usage: $0 [pi5] [--skip-patches] (Raspberry Pi 5 only)" >&2; exit 1 ;;
    esac
done

BOARD=pi5
RASPI=5
KERNEL=kernel_2712.img

if [ ! -f "$SRC_DIR/sdcard/config.txt" ]
then
    echo "Must be run from the BM2600Pad root directory." >&2
    exit 1
fi

for tool in make patch makeinfo git
do
    if ! command -v $tool >/dev/null 2>&1
    then
        echo "Missing $tool. On Debian/Ubuntu: sudo apt-get install build-essential texinfo git" >&2
        exit 1
    fi
done

BUILT_FOR=$(sed -n 's/^RASPPI = //p' "$CIRCLE_HOME/Config.mk" 2>/dev/null || true)
if [ -n "$BUILT_FOR" ] && [ "$BUILT_FOR" != "$RASPI" ]
then
    echo "circle-stdlib is built for Pi $BUILT_FOR. Run ./clean_all.sh first." >&2
    exit 1
fi

source "$SRC_DIR/get_gnu_toolchain.sh"

# Fetch circle-stdlib v21 (Circle Step51.1.1) via git submodule or direct clone.
if [ ! -f "$CIRCLE_HOME/Rules.mk" ]
then
    echo "Fetching circle-stdlib (v21)..."
    if [ -d "$SRC_DIR/.git" ] && git -C "$SRC_DIR" submodule status third_party/circle-stdlib >/dev/null 2>&1
    then
        git -C "$SRC_DIR" submodule update --init third_party/circle-stdlib
    elif [ ! -f "$CIRCLE_STDLIB/configure" ]
    then
        rm -rf "$CIRCLE_STDLIB"
        git clone --branch v21 --depth 1 https://github.com/smuehlst/circle-stdlib "$CIRCLE_STDLIB"
    fi
    git -C "$CIRCLE_STDLIB" submodule update --init --depth 1 libs/circle libs/circle-newlib
    git -C "$CIRCLE_HOME" submodule update --init --depth 1 addon/wlan/hostap
fi

echo "=============================================================="
echo "APPLY PATCHES"
echo "=============================================================="
if [ "$SKIP_PATCHES" = "1" ]
then
    echo "Skipping patches"
else
    cd "$CIRCLE_HOME"
    git reset -q --hard HEAD
    git clean -q -fd
    for p in "$SRC_DIR"/src/patches/circle_*.diff
    do
        echo "  $(basename "$p")"
        patch -s -p1 < "$p"
    done
fi

echo "=============================================================="
echo "BUILD CIRCLE-STDLIB for Raspberry Pi $RASPI (64-bit)"
echo "=============================================================="
cd "$CIRCLE_STDLIB"
find . -name config.cache -delete
./configure --raspberrypi=$RASPI --kernel-max-size 16 -p aarch64-none-elf-
make -C libs/circle clean >/dev/null 2>&1 || true
make -j"$(nproc)"

echo "=============================================================="
echo "BUILD ADDONS (fatfs)"
echo "=============================================================="
make -C "$CIRCLE_HOME/addon/fatfs" -j"$(nproc)"

echo "=============================================================="
echo "BUILD KERNEL ($KERNEL)"
echo "=============================================================="
cd "$SRC_DIR"
make clean >/dev/null 2>&1 || true
rm -rf build/a2600
make -j"$(nproc)"
echo
echo "Built $KERNEL for $BOARD"
