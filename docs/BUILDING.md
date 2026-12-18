# Building BM2600Pad from Source

BM2600Pad builds on **Linux (Debian/Ubuntu x86_64)** or via the included **GitHub Actions** workflows.

---

## 1. Building the Raspberry Pi 5 Kernel & SD Card Image

### Prerequisites (Debian / Ubuntu)

```bash
sudo apt-get update
sudo apt-get install -y build-essential texinfo wget curl xz-utils zip git
```

### Build Everything (PC Unit Tests + `kernel_2712.img` + SD Card Zip)

```bash
./build_sdcard.sh pi5
```

What this script does:
1. Runs all PC host unit tests:
   - `tools/hostsim/run_tests.sh` — tests UART3 RP2040 framing, POT-to-Ohms scaling, BM800Pad GPIO auto-detection, live Stella `Console` 4-paddle & 2-joystick emulation (`SWCHA` / `INPT0–3`), and OSD rendering.
   - `tools/pi4kms/run_tests.sh` — tests Raspberry Pi 5 KMS display list & HDMI PHY math.
   - `tools/pi4scaler/run_tests.sh` — tests ARM scaler/CRT math and multicore frame sharing.
2. Downloads and caches the pinned **Arm GNU Toolchain 15.2.rel1 (`aarch64-none-elf`)** via `get_gnu_toolchain.sh` (into `~/.cache/bm2600pad/toolchains`).
3. Fetches `third_party/circle-stdlib` (`v21`), applies `src/patches/circle_*.diff`, builds Circle + newlib + fatfs for Pi 5 (`RASPPI=5`), and compiles `kernel_2712.img`.
4. Stages the FAT32 boot partition in `build/sdcard/`, verifies completeness with `check_release_files.sh`, and packages `build/bm2600pad-rpi5-sdcard.zip`.

### Fast Incremental Kernel Rebuild

After the first build, rebuild only changed source files without rebuilding `circle-stdlib`:

```bash
./build_sdcard.sh pi5 --skip-patches
```

---

## 2. Building the Waveshare RP2040-Zero Paddle Firmware

A prebuilt binary is already checked into [`build/rp2040/bma800xl_rp2040_zero_paddles.uf2`](../build/rp2040/bma800xl_rp2040_zero_paddles.uf2). To rebuild it from `firmware/rp2040_paddles/`:

```bash
sudo apt-get install -y cmake gcc-arm-none-eabi libnewlib-arm-none-eabi libstdc++-arm-none-eabi-newlib
git clone --depth 1 --branch 1.5.1 https://github.com/raspberrypi/pico-sdk.git ~/pico-sdk
git -C ~/pico-sdk submodule update --init --depth 1 lib/tinyusb

export PICO_SDK_PATH="$HOME/pico-sdk"
cmake -S firmware/rp2040_paddles -B build/rp2040 -DPICO_BOARD=waveshare_rp2040_zero
cmake --build build/rp2040 -j"$(nproc)"
```

---

## 3. GitHub Actions CI & Releases

Four workflows are included under `.github/workflows/`:

- **`build.yml`** — Runs PC unit tests, compiles `kernel_2712.img`, stages `build/sdcard/`, and uploads `bm2600pad-rpi5-sdcard` and `bm2600pad-rpi5-sdcard-zip`.
- **`rp2040_firmware.yml`** — Builds `bma800xl_rp2040_zero_paddles.uf2` with Pico SDK 1.5.1.
- **`pcb_gerbers.yml`** — Regenerates the Dual DE-9 HAT KiCad PCB, fills GND copper, verifies zero KiCad DRC errors, and exports Gerbers/drills.
- **`release.yml`** — On pushing a `v*` tag, builds and attaches the SD card zip, RP2040 UF2, PCB Gerbers, and case STLs to a GitHub Release.
