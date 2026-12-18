# Installing BM2600Pad

## 1. Requirements

- **Raspberry Pi 5**, **Raspberry Pi 500**, or **Raspberry Pi 500+**
- **MicroSD card** formatted as **FAT32** (any size; 1 GB+ is plenty)
- **HDMI display** (and optional HDMI audio or USB/Bluetooth-dongle-free wired USB controller)
- **For real Atari Joysticks & Paddles:**
  - The **BM800Pad Dual DE-9 Breadboard Circuit** or **Dual DE-9 Pi 5 HAT PCB** (see [WIRING_SCHEMATIC.md](WIRING_SCHEMATIC.md) and [../hardware/pcb/README.md](../hardware/pcb/README.md))
  - A **Waveshare RP2040-Zero** flashed with the shared BM800Pad/BM2600Pad 4-paddle firmware (`bma800xl_rp2040_zero_paddles.uf2`)
  - Original Atari CX40 joysticks and/or Atari CX30 paddle pairs (up to 4 paddles total)

---

## 2. Preparing the SD Card

1. Format your microSD card as **FAT32** (MBR partition table).
2. Extract the contents of **`bm2600pad-rpi5-sdcard.zip`** (from GitHub Releases / Actions, or from `build/sdcard/` after running `./build_sdcard.sh pi5`) directly to the **root** of the SD card so you have:

```text
SD:/
├── kernel_2712.img
├── config.txt
├── cmdline.txt
├── bcm2712-rpi-5-b.dtb
├── bcm2712-rpi-500.dtb
├── bcm2712d0-rpi-5-b.dtb
├── overlays/
│   └── bcm2712d0.dtbo
├── roms/               <-- put your Atari 2600 games (.a26, .bin, .rom, .zip) here
├── states/             <-- save states (.s0-.s9) are stored here automatically
├── licenses/
├── COPYING.linux
├── LICENSE.txt
└── README.txt
```

3. Copy your Atari 2600 cartridge ROMs (`.a26`, `.bin`, `.rom`, or `.zip`) into `SD:/roms/`. You can also put ROMs on up to three FAT32 USB flash drives (`USB:/`, `USB2:/`, `USB3:/`).

---

## 3. Flashing the Waveshare RP2040-Zero Firmware

> **Already built BM800Pad?** You do **not** need to reflash your RP2040-Zero or change any wiring! BM2600Pad uses the **exact same** `bma800xl_rp2040_zero_paddles.uf2` binary and UART3 protocol.

If setting up a new Waveshare RP2040-Zero:

1. **Disconnect the RP2040-Zero from the Raspberry Pi 5** (or unplug the Pi 5 Pin 2 `5V` jumper) before connecting USB-C to a PC.
2. Hold down the **BOOT** button on the RP2040-Zero and plug it into your PC with a USB-C data cable.
3. Release **BOOT** — a removable drive named **`RPI-RP2`** appears.
4. Copy [`build/rp2040/bma800xl_rp2040_zero_paddles.uf2`](../build/rp2040/bma800xl_rp2040_zero_paddles.uf2) onto `RPI-RP2`.
5. The board reboots automatically and its onboard WS2812 RGB LED (`GP16`) glows **dim green** (220 kΩ Atari divider mode) and brightens briefly whenever a paddle knob is turned.

---

## 4. First Boot & Verification

1. Plug your Dual DE-9 HAT or breadboard wiring onto the Raspberry Pi 5's 40-pin header (verify multimeter checks in [WIRING_SCHEMATIC.md](WIRING_SCHEMATIC.md) first!).
2. Insert the SD card, connect HDMI and power.
3. BM2600Pad boots directly into the **Atari 2600 ROM Browser** in ~2 seconds.
4. Press **F1** (or **Select+Start** / **Home** on a USB gamepad), go to **Controllers & Paddles → Controller & Paddle Test** to verify live joystick directions, fire buttons, and `POT0–POT3` paddle bars!
5. Load a joystick game (e.g., *Pitfall!*, *River Raid*, *Space Invaders*) or a paddle game (e.g., *Breakout*, *Kaboom!*, *Warlords* for 4 players) and play!
