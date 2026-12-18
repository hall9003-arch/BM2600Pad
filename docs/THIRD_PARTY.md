# Third-Party Software & Acknowledgements

BM2600Pad builds directly on the work of the following open-source projects and authors:

- **[Stella](https://stella-emu.github.io/)** (Copyright © 1995–2014 Bradford W. Mott, Stephen Anthony, and the Stella Team; libretro `stella2014` adaptation) — Atari 2600 VCS emulator core. Licensed under **GPL-2.0** (`sdcard/licenses/Stella.txt`, `sdcard/licenses/GPL-2.0.txt`).
- **[BM800Pad](https://github.com/hall9003-arch/BM800Pad)** & **[BMA800XL](https://github.com/aminch/bma800xl)** (Copyright © 2026 aminch and hall9003-arch) — Raspberry Pi 5 bare-metal Circle foundation, KMS/HVS direct display driver, V3D 7.1 GPU CRT renderer, HDMI audio driver, Dual DE-9 GPIO joystick/paddle architecture, RP2040-Zero 4-paddle firmware, HAT PCB, and case design. Licensed under **GPL-3.0** / **Apache-2.0**.
- **[RPIMultiEmu](https://github.com/hall9003-arch/RPIMultiEmu)** — Bare-metal Stella port (`src/a2600/`), DRC audio sync (`src/av/audio_sync.h`), and OSD framework. Licensed under **GPL-3.0**.
- **[BMC64](https://github.com/randyrossi/bmc64)** (Copyright © Randy Rossi) — Bare-metal Circle kernel patterns and GPIO Config 1 joystick pinout. Licensed under **GPL-3.0** / **Apache-2.0**.
- **[Circle](https://github.com/rsta2/circle)** (Copyright © Rene Stange) and **[circle-stdlib](https://github.com/smuehlst/circle-stdlib)** (Copyright © Stephan Mühlstrasser) — C++ bare-metal Raspberry Pi environment, USB host stack, FatFs, and newlib C standard library. Licensed under **GPL-3.0** (newlib/libgloss under BSD/MIT licences in `sdcard/licenses/`).
- **[miniz](https://github.com/richgel999/miniz)** — Single-file DEFLATE/ZIP library for `.zip` ROM loading. Licensed under **MIT** (`sdcard/licenses/miniz.txt`).
- **[crt-pi](https://github.com/libretro/glsl-shaders)** (davej) — CRT scanline/shadow-mask shader inspiration. Licensed under **GPL-2.0** (`sdcard/licenses/crt-pi.txt`).
- **Raspberry Pi Pico SDK** (`ws2812.pio` & RP2040 hardware libraries) — BSD-3-Clause, used in `firmware/rp2040_paddles/`.
- **Raspberry Pi 5 Device Trees** (`bcm2712-*.dtb`, `bcm2712d0.dtbo`) — From the Raspberry Pi Linux kernel (**GPL-2.0**, `COPYING.linux`).
