#!/bin/bash
#
# Tests the pure-calculation parts of the Pi 5 direct display driver (src/kms/pi5/).
#

set -eu

HERE=$(cd "$(dirname "$0")" && pwd)
make -s -C "$HERE"
"$HERE/build/pi5kms_test"
