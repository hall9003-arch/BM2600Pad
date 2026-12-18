# BM2600Pad — Bare-Metal Atari 2600 for Raspberry Pi 5 with GPIO Joysticks & 4 Paddles

**BM2600Pad** is a bare-metal Atari 2600 (VCS) emulator for the **Raspberry Pi 5, Pi 500, and Pi 500+** (`kernel_2712.img`, 64-bit). Built on the **BM800Pad** bare-metal Raspberry Pi 5 platform and **RPIMultiEmu**'s **Stella** Atari 2600 core, it boots straight into the Atari 2600 with **no Linux underneath**, sub-millisecond input latency, exact 59.92 Hz NTSC / 50 Hz PAL frame pacing, V3D 7.1 GPU CRT shaders, and **native hardware support for real Atari DE-9 joysticks and up to 4 Atari CX30 paddles** using the **exact same Raspberry Pi 5 GPIO wiring, Waveshare RP2040-Zero firmware, Dual DE-9 HAT PCB, and 3D-printable case as BM800Pad**.

## Key Features

- **Hardware-identical to BM800Pad:** Reuse your exact existing **BM800Pad Dual DE-9 breadboard or HAT PCB** and **Waveshare RP2040-Zero** (`bma800xl_rp2040_zero_paddles.uf2`) without changing a single wire or reflashing the RP2040.
- **2 Joysticks, 4 Paddles, or Mixed:** Plug in 2 Atari CX40 joysticks, 1 joystick + 2 paddles, or all **4 Atari CX30 paddles** (*Warlords*, *Super Breakout*, *Video Olympics*, *Kaboom!*, *Breakout*, *Circus Atari*, *Night Driver*).
- **Automatic Hot-Plug Detection (`joy1_mode=auto`, `joy2_mode=auto`):** Enabled out of the box in `cmdline.txt`. Unplugging a joystick and plugging in CX30 paddles automatically switches that DE-9 port between Joystick and Paddles (with manual overrides and a **Live Controller & Paddle Test** in the **F1** OSD menu).
- **Direct Analog Stella Integration:** RP2040-Zero samples all 4 potentiometers (`GP26–GP29`, 12-bit ADC) at 1000 Hz, linearizes the `220 kΩ` divider curve to `0–228` (or `0xFF` when absent), and streams 6-byte frames over **UART3 (`GPIO 9 / RXD3`, Pin 21) at 921,600 baud**. BM2600Pad injects the hardware resistance directly into Stella's `Paddles` controller (`INPT0–INPT3`) with configurable sweep range (`1.0 MΩ` authentic default, `1.4 MΩ` wide, `850 kΩ` tight) and exact Atari 2600 `SWCHA` fire button mapping.
- **Exact Video & Audio Sync:** Direct Pi 5 KMS/HVS display driver locks HDMI output to the Atari 2600's native refresh rate (`59.92 Hz` NTSC / `50 Hz` PAL) with V3D 7.1 GPU CRT/smooth shaders and 48 kHz HDMI audio with dynamic rate control (DRC).
- **ROM Browser & Save States:** Load `.a26`, `.bin`, `.rom`, and `.zip` cartridges from `SD:/roms` or up to 3 hot-pluggable USB flash drives (`USB:/`, `USB2:/`, `USB3:/`), with 10 save-state slots per game (`SD:/states/`).
- **Instant Off:** No Linux filesystem to corrupt — just switch off power (settings and save states flush immediately), or press the Pi 5 power button for a clean shutdown.

## Supported Hardware

- **Raspberry Pi 5**, **Raspberry Pi 500**, and **Raspberry Pi 500+** (`kernel_2712.img`, 64-bit).
- **Real Atari Controllers (via GPIO + RP2040-Zero):**
  - DE-9 Port 1 (`J1`): GPIO `17, 18, 27, 22, 23` + RP2040 `GP26/ADC0` (`POT0`), `GP27/ADC1` (`POT1`).
  - DE-9 Port 2 (`J2`): GPIO `5, 6, 12, 13, 19` + RP2040 `GP28/ADC2` (`POT2`), `GP29/ADC3` (`POT3`).
  - UART3 Paddle Stream: RP2040 `GP0 (UART0 TX)` → `330 Ω` → RPi 5 Pin 21 (`GPIO 9 / RXD3`) at `921,600` baud (UART0 `GPIO 14/15` stays free for 115,200 baud debug logs).
- **USB Controllers:** USB keyboards, up to 4 USB gamepads, and USB mice (mouse horizontal axis fallback for Paddle 0 when GPIO paddles are not active on Port 1).

## Quick Start

1. **Prepare the SD Card:** Format a microSD card as **FAT32** and copy the contents of `bm2600pad-rpi5-sdcard.zip` (or `build/sdcard/` after building) to the root of the card.
2. **Add Atari 2600 Games:** Copy your `.a26`, `.bin`, `.rom`, or `.zip` cartridges into `SD:/roms/` (or onto a FAT32 USB flash drive).
3. **Flash RP2040-Zero (Skip if already flashed for BM800Pad!):** Hold **BOOT**, plug the Waveshare RP2040-Zero into a PC via USB-C, and drag-and-drop [`build/rp2040/bma800xl_rp2040_zero_paddles.uf2`](build/rp2040/bma800xl_rp2040_zero_paddles.uf2) onto `RPI-RP2`.
4. **Boot:** Insert the SD card into the Raspberry Pi 5 and power on. The ROM browser opens automatically; select a cartridge with **Enter** / **Gamepad A** / **GPIO Joystick 1 Fire**.

See [docs/INSTALLATION.md](docs/INSTALLATION.md), [docs/WIRING_SCHEMATIC.md](docs/WIRING_SCHEMATIC.md), and [docs/USER_GUIDE.md](docs/USER_GUIDE.md) for complete setup instructions.

## Keyboard & Gamepad Controls

| Input | Action |
| :--- | :--- |
| **F1** or **Esc** | Open / close BM2600Pad OSD Menu |
| **F2** | Console **Reset** (Start Game) |
| **F3** | Console **Select** (Game Mode / Variation) |
| **F4** | Toggle **TV Type** (Color / B&W) |
| **F5** / **F6** | Toggle **Left** / **Right Difficulty** (B Novice / A Pro) |
| **F7** / **F8** | Quick **Save** / **Load** State (active slot 0–9) |
| **F12** | Hard Console Reset |
| **Arrow Keys + Z / LCtrl / Space** | Player 1 Joystick + Fire |
| **W A S D + F** | Player 2 Joystick + Fire |
| **Gamepad Select+Start** or **Home** | Open / close OSD Menu |
| **Gamepad Start** / **Select** | Console **Reset** / **Select** |
| **Gamepad Select+R** / **Select+L** | Quick **Save** / **Load** State |

## Building from Source

On Linux (Debian/Ubuntu) or via the included GitHub Actions workflows (`.github/workflows/build.yml`):

```bash
./build_sdcard.sh pi5
```

This runs the PC unit tests (`tools/hostsim`, `tools/pi4kms`, `tools/pi4scaler`), builds `kernel_2712.img`, stages the FAT32 SD card files in `build/sdcard/`, and creates `build/bm2600pad-rpi5-sdcard.zip`. See [docs/BUILDING.md](docs/BUILDING.md).

## Repository Layout

```text
src/main.cpp, kernel.cpp   Pi 5 Circle kernel: USB, GPIO joysticks, UART3 RP2040 paddle receiver
src/a2600/                 BM2600Pad Stella port: input, GPIO/paddle auto-detect, OSD & live test
src/av/, kms/pi5/, v3d/    Pi 5 KMS/HVS direct display, V3D 7.1 CRT shaders, 48 kHz HDMI DRC audio
src/pi45/                  Pi 5 power button and active cooler fan control
third_party/stella/        Stella 2014 Atari 2600 emulator core (with direct resistance hook)
third_party/miniz/         In-memory ZIP ROM extraction
third_party/circle-stdlib  Circle + newlib submodule (v21)
firmware/rp2040_paddles/   Existing Waveshare RP2040-Zero 4-paddle firmware (shared with BM800Pad)
build/rp2040/              Prebuilt bma800xl_rp2040_zero_paddles.uf2 ready to flash
hardware/ & build/pcb,case Dual DE-9 Pi 5 HAT PCB (KiCad, Gerbers, BOM) and 3D-printable case STL
sdcard/                    Pi 5 DTBs, overlays, config.txt, cmdline.txt, and third-party licences
tools/hostsim/             PC unit tests (UART3 parser, auto-detect, Stella 4-paddle & joystick tests)
docs/                      Full documentation and SVG breadboard / schematic wiring diagrams
```

## Licence

BM2600Pad is free software under the **GNU General Public License version 3** (see [LICENSE](LICENSE)). It incorporates open-source software under their own licences (including Stella under GPL-2.0); see [docs/THIRD_PARTY.md](docs/THIRD_PARTY.md).
