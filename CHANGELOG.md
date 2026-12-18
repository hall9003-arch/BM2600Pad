# Changelog

## v1.0.0 — Initial BM2600Pad Release

- **Bare-metal Atari 2600 for Raspberry Pi 5 / Pi 500 / Pi 500+** (`kernel_2712.img`, 64-bit) powered by **Stella** (from RPIMultiEmu) on the **BM800Pad** Circle Pi 5 platform.
- **Exact BM800Pad GPIO Joystick & 4-Paddle Hardware Parity:**
  - Direct 5-pin per port GPIO joysticks on DE-9 Port 1 (`GPIO 17, 18, 27, 22, 23`) and Port 2 (`GPIO 5, 6, 12, 13, 19`).
  - Dedicated **UART3 (`GPIO 8/9`, 921,600 baud)** binary receiver for the existing **Waveshare RP2040-Zero** 4-paddle firmware (`bma800xl_rp2040_zero_paddles.uf2`, `[0xAA, 0x55, POT0, POT1, POT2, POT3]` with `0xFF` absent sentinel and 500 ms stale timeout).
  - Per-port **Auto-Detection (`joy1_mode=auto`, `joy2_mode=auto`)** enabled by default in `cmdline.txt`, hot-switching each DE-9 port between Joystick and Paddles automatically.
- **Authentic Atari 2600 CX30 Paddle Mapping:**
  - Direct resistance injection into Stella `Paddles` (`INPT0–INPT3`) with zero deadband lag, full `Controller_SwapPaddles` support, and configurable sweep range (`1.0 MΩ` authentic, `1.4 MΩ` wide, `850 kΩ` tight).
  - Accurate paddle fire button mapping (matching BM800Pad): DE-9 Pin 3 (Left, `GPIO 27`/`12`) → Paddle A (0/2) Fire; DE-9 Pin 4 (Right, `GPIO 22`/`13`) → Paddle B (1/3) Fire.
  - Manual `Paddles` mode override automatically forces Stella's controller type to `Paddles` for homebrew/unlisted paddle ROMs.
- **Enhanced OSD & Diagnostics:**
  - Dedicated **Controllers & Paddles** menu and real-time **Live Controller & Paddle Test** screen displaying all 10 GPIO lines, `POT0–POT3` readings + bar meters, and Paddle A/B fire buttons.
- **Complete Project Deliverables:**
  - Prebuilt RP2040-Zero `.uf2` firmware, Dual DE-9 HAT PCB KiCad/Gerber files, 3D-printable case STLs, breadboard & schematic SVGs, PC hostsim unit tests, and GitHub Actions CI/Release workflows.
