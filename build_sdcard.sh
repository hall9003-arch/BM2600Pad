#!/bin/bash
#
# build_sdcard.sh - builds BM2600Pad for Raspberry Pi 5 (kernel_2712.img),
# stages the complete FAT32 SD card files in build/sdcard/, verifies them,
# and packages build/bm2600pad-rpi5-sdcard.zip.
#
#   ./build_sdcard.sh [pi5] [--skip-patches] [--skip-tests]
#

set -euo pipefail

SRC_DIR=$(cd "$(dirname "$0")" && pwd)
BUILD_DIR="$SRC_DIR/build"
STAGING_DIR="$BUILD_DIR/sdcard"
ZIP_PATH="$BUILD_DIR/bm2600pad-rpi5-sdcard.zip"
CIRCLE_CONFIG="$SRC_DIR/third_party/circle-stdlib/libs/circle/Config.mk"

SKIP_PATCHES=0
SKIP_TESTS=0

for arg in "$@"
do
    case "$arg" in
        pi5) ;;
        --skip-patches) SKIP_PATCHES=1 ;;
        --skip-tests) SKIP_TESTS=1 ;;
        *) echo "Usage: $0 [pi5] [--skip-patches] [--skip-tests] (Raspberry Pi 5 only)" >&2; exit 1 ;;
    esac
done

cd "$SRC_DIR"

built_board() {
    local raspi
    raspi=$(sed -n 's/^RASPPI = //p' "$CIRCLE_CONFIG" 2>/dev/null || true)
    if [ "$raspi" = "5" ]
    then
        echo "pi5"
    fi
}

if [ "$SKIP_TESTS" -eq 0 ]
then
    echo "=============================================================="
    echo "RUNNING PC UNIT TESTS"
    echo "=============================================================="
    run_tests() {
        if ! "$@"
        then
            echo "BUILD FAILED: $1 failed." >&2
            exit 1
        fi
    }
    run_tests "$SRC_DIR/tools/hostsim/run_tests.sh"
    run_tests "$SRC_DIR/tools/pi4kms/run_tests.sh"
    run_tests "$SRC_DIR/tools/pi4scaler/run_tests.sh"
fi

KERNEL=kernel_2712.img
echo "=============================================================="
echo "BUILDING BM2600Pad for pi5 ($KERNEL)"
echo "=============================================================="
if [ "$SKIP_PATCHES" -eq 1 ] && [ "$(built_board)" = "pi5" ]
then
    source "$SRC_DIR/get_gnu_toolchain.sh"
    make -j"$(nproc)"
else
    ./clean_all.sh
    ./make_all.sh pi5
fi

if [ ! -f "$SRC_DIR/$KERNEL" ]
then
    echo "Expected kernel was not created: $KERNEL" >&2
    exit 1
fi

rm -rf "$STAGING_DIR"
mkdir -p "$STAGING_DIR"

# Raspberry Pi 5 device trees (with overlays/), config, cmdline, and kernel.
cp -r "$SRC_DIR"/sdcard/firmware/* "$STAGING_DIR/"
cp "$SRC_DIR/sdcard/config.txt" "$SRC_DIR/sdcard/cmdline.txt" "$STAGING_DIR/"
cp "$SRC_DIR/$KERNEL" "$STAGING_DIR/"
cp "$SRC_DIR/LICENSE" "$STAGING_DIR/LICENSE.txt"
cp -r "$SRC_DIR/sdcard/licenses" "$STAGING_DIR/"
cp "$SRC_DIR/docs/SDCARD_README.txt" "$STAGING_DIR/README.txt"

# Folders for the user's Atari 2600 ROMs and save states.
mkdir -p "$STAGING_DIR/roms" "$STAGING_DIR/states"
printf '%s\r\n' "Atari 2600 ROM images: .a26 .bin .rom .zip (place games here or on a USB drive)" > "$STAGING_DIR/roms/README.txt"
printf '%s\r\n' "Saved states: .s0-.s9 (Save/Load State in F1 menu, or F7/F8, or Select+R/L)" > "$STAGING_DIR/states/README.txt"

if ! "$SRC_DIR/check_release_files.sh" "$STAGING_DIR"
then
    echo "BUILD FAILED: the SD card files in $STAGING_DIR are not complete." >&2
    exit 1
fi

if command -v zip >/dev/null 2>&1
then
    rm -f "$ZIP_PATH"
    (cd "$STAGING_DIR" && zip -q -r "$ZIP_PATH" .)
    echo "Packaged SD card zip: $ZIP_PATH"
fi

echo "Staged boot partition files for pi5 in $STAGING_DIR ($(sh tools/version.sh))"
