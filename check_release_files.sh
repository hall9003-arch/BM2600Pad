#!/bin/bash
#
# check_release_files.sh - checks that a staged BM2600Pad SD card directory
# contains every file required to boot on Raspberry Pi 5 / Pi 500 / Pi 500+.
#

set -euo pipefail

if [ $# -ne 1 ]
then
    echo "Usage: $0 <staged-sdcard-dir>" >&2
    exit 1
fi

DIR=$1
FAIL=0

need_file() {
    if [ ! -f "$DIR/$1" ]
    then
        echo "MISSING FILE: $1" >&2
        FAIL=1
    elif [ ! -s "$DIR/$1" ]
    then
        echo "EMPTY FILE:   $1" >&2
        FAIL=1
    fi
}

need_dir() {
    if [ ! -d "$DIR/$1" ]
    then
        echo "MISSING DIR:  $1" >&2
        FAIL=1
    fi
}

need_file "kernel_2712.img"
need_file "config.txt"
need_file "cmdline.txt"
need_file "bcm2712-rpi-5-b.dtb"
need_file "bcm2712-rpi-500.dtb"
need_file "bcm2712d0-rpi-5-b.dtb"
need_file "overlays/bcm2712d0.dtbo"
need_file "COPYING.linux"
need_file "LICENSE.txt"
need_file "README.txt"
need_dir  "roms"
need_file "roms/README.txt"
need_dir  "states"
need_file "states/README.txt"
need_dir  "licenses"
need_file "licenses/README.txt"
need_file "licenses/Stella.txt"
need_file "licenses/GPL-2.0.txt"

if ! grep -q "kernel=kernel_2712.img" "$DIR/config.txt"
then
    echo "BAD config.txt: missing kernel=kernel_2712.img" >&2
    FAIL=1
fi

if ! grep -q "gpio_joysticks=1" "$DIR/cmdline.txt"
then
    echo "BAD cmdline.txt: missing gpio_joysticks=1" >&2
    FAIL=1
fi

if [ "$FAIL" -ne 0 ]
then
    exit 1
fi

echo "Verified BM2600Pad Pi 5 SD card staging directory: $DIR"
