# Raspberry Pi 5 Architecture (`BM2600Pad`)

BM2600Pad targets the **Raspberry Pi 5, Pi 500, and Pi 500+** (`BCM2712`, 64-bit `kernel_2712.img`), inheriting the bare-metal Pi 5 display, GPU, audio, and board-control stack developed in **BMA800XL / BM800Pad** and **RPIMultiEmu**.

## Multicore Partitioning

| Core | Responsibility |
| :--- | :--- |
| **Core 0** | Circle interrupts, USB host plug-and-play (keyboards, gamepads, mice, USB flash drives), **RP2040-Zero UART3 921,600 baud paddle packet reader**, Pi 5 power button & active cooler fan polling, and Core 1 watchdog |
| **Core 1** | **Stella** Atari 2600 CPU/TIA/RIOT emulation, GPIO joystick & paddle input integration, OSD menu, FAT32 ROM loading & save states, audio resampling |
| **Cores 2 & 3** | Parallel ARM scaling / CRT scanline workers (when `crt_gpu=0` fallback is used) |

## Direct KMS Display & V3D 7.1 GPU

- **Exact Refresh Rate Matching (`src/kms/pi5/`):** The direct HDMI/HVS KMS driver computes exact HDMI PHY timings to match the loaded cartridge's refresh rate (`59.92 Hz` NTSC, `~50.0 Hz` PAL) so scrolling and paddle motion are tear-free and judder-free.
- **V3D 7.1 GPU Shaders (`src/v3d/`):** Hardware-accelerated sharp nearest-neighbor, smooth bilinear (`smooth=1`), and `crt-pi` scanline/shadow-mask (`crt_shader=1`, optional `crt_curvature=1`) shaders render the 320×292 doubled-width TIA framebuffer cleanly to 720p or 1080p HDMI output.
- **Resolution Control:** The Pi 5 firmware ignores `hdmi_mode` once the KMS driver takes over; choose `auto`, `1920x1080`, or `1280x720` in **F1 → Video & Display** or via `resolution=` in `cmdline.txt`.

## HDMI Audio with Dynamic Rate Control (DRC)

- Stella's TIA synthesizes audio at `31,400 Hz`.
- `src/a2600/platform.cpp` runs a DC-blocking filter followed by a phase-continuous DRC resampler (`src/av/audio_sync.h`) outputting `48,000 Hz` stereo to Pi 5 HDMI audio (`src/av/hdmisound.cpp`), continuously nudging the resample ratio by tiny fractions of a percent to keep the DMA queue centered with zero clicks or buffer underruns.

## Serial Ports (UART0 vs UART3)

- **UART0 (`GPIO 14 TX / GPIO 15 RX`, Pins 8 & 10, `115,200` baud):** Dedicated to optional Circle debug console logging (`enable_logging=uart` or `enable_logging=file`).
- **UART3 (`GPIO 8 TX / GPIO 9 RX`, Pins 24 & 21, `921,600` baud):** Dedicated to the Waveshare RP2040-Zero 4-paddle binary stream (`[0xAA, 0x55, POT0, POT1, POT2, POT3]`), keeping console logging and paddle data completely isolated.

## Power Button & Active Cooler (`src/pi45/`)

- Short-pressing the Raspberry Pi 5 physical power button saves `SD:/bm2600pad.cfg` and triggers a clean `CBcmWatchdog::PartitionHalt` power-off.
- The Pi 5 active cooler fan is thermally regulated automatically from the SoC temperature sensor.
