# BM2600Pad User Guide

## 1. Controls Overview

### Real Atari DE-9 Controllers (Ports 1 & 2)

`sdcard/cmdline.txt` ships with:

```text
fast=true audio_out=auto gpio_joysticks=1 joy1_mode=auto joy2_mode=auto
```

Both DE-9 ports (`J1` = Left/Port 1, `J2` = Right/Port 2) are ready out of the box for any combination of real Atari controllers:

- **2 Joysticks:** Plug CX40 joysticks into `J1` and `J2`.
- **1 Joystick + 2 Paddles:** Mix freely on either port.
- **4 Paddles:** Plug a CX30 paddle pair into `J1` (Paddles 1 & 2) and a second CX30 pair into `J2` (Paddles 3 & 4) for 4-player *Warlords*, *Super Breakout*, and *Video Olympics*.

#### How Auto-Detection Works (`Auto (GPIO)`)

BM2600Pad uses the exact same hot-plug auto-detection logic developed for **BM800Pad**:

1. The RP2040-Zero monitors the `220 kΩ` pull-down resistors (`R2–R5`) on DE-9 Pins 9 & 5.
2. When a port is empty or has a standard Atari CX40 joystick attached, Pins 9 & 5 sit at `0 V` and the RP2040 transmits `0xFF` (absent). BM2600Pad keeps that port in **Joystick** mode.
3. When an Atari CX30 paddle pair is plugged in, the `1 MΩ` pots pull Pins 9 & 5 above threshold and the RP2040 transmits live `0–228` values. BM2600Pad immediately switches that port to **Paddles** mode (`Auto (Paddles)`).
4. If you plug in a non-standard controller (such as an Atari 7800 ProLine or Sega Genesis pad) that drives Pin 5/9, pressing Up, Down, or Fire (DE-9 Pins 1, 2, 6 — physically absent on CX30 paddles) automatically switches the port back to **Joystick** until a paddle knob turns by ≥ 8 counts, or you can lock the port to **Joystick** manually in **F1 → Controllers & Paddles**.

#### Homebrew / Unlisted Paddle ROMs

Stella's built-in MD5 database automatically configures all commercial Atari 2600 paddle cartridges (*Breakout*, *Super Breakout*, *Kaboom!*, *Warlords*, *Circus Atari*, *Night Driver*, *Video Olympics*, *Canyon Bomber*, *Astroblast*, *Demons to Diamonds*, etc.). If you load a homebrew or unlisted paddle ROM that Stella defaults to `Joystick`, open **F1 → Controllers & Paddles** and set **Port 1 GPIO Mode** (and/or **Port 2 GPIO Mode**) to **`Paddles`** — BM2600Pad immediately switches Stella's emulated jack to `Paddles` without needing to reload the ROM.

#### Paddle Sweep Range

In **F1 → Controllers & Paddles → Paddle Sweep Range** (or `paddle_range=` in `cmdline.txt` / `bm2600pad.cfg`):

- **`1.0M Authentic`** (`authentic`, default): Maps `POT 0–228` linearly across `0–1.0 MΩ`, closely matching a real Atari 2600 CX30 potentiometer's active throw.
- **`1.4M Wide`** (`wide`): Maps `POT 0–228` across `0–1.4 MΩ` (matches Stella's Stelladaptor/2600-daptor full-scale range if a game needs extra left-edge margin).
- **`850k Tight`** (`tight`): Maps `POT 0–228` across `0–850 kΩ` for tighter sensitivity / wider knob travel across the playfield.

---

### Keyboard Controls

| Key | Function |
| :--- | :--- |
| **F1** or **Esc** | Open / close BM2600Pad OSD Menu |
| **F2** | Console **Reset** (Start Game) |
| **F3** | Console **Select** (Select Game Variation) |
| **F4** | Toggle **TV Type** (Color / B&W) |
| **F5** | Toggle **Left Difficulty** (B Novice / A Pro) |
| **F6** | Toggle **Right Difficulty** (B Novice / A Pro) |
| **F7** | Quick Save State (current slot) |
| **F8** | Quick Load State (current slot) |
| **F12** | Hard Console Reset |
| **Arrows + Z / LCtrl / Space** | Player 1 Joystick + Fire (X / LAlt = Genesis Button B) |
| **W A S D + F** | Player 2 Joystick + Fire (G = Genesis Button B) |

### USB Gamepads & Mouse

- **D-Pad / Left Stick:** Directions (or digital paddle movement when GPIO paddles are not active on that port).
- **A / B:** Primary Fire (on Genesis/BoosterGrip cartridges, **B** maps to secondary Fire 5).
- **Start:** Console **Reset** (Start Game).
- **Select:** Console **Select** (Game Mode).
- **Select + Start** (or **Home**): Open / close OSD Menu.
- **Select + R / Select + L:** Quick Save / Load State.
- **USB Mouse:** Controls Paddle 0 horizontally (left-click = Fire) whenever GPIO paddles are not active on Port 1.

---

## 2. On-Screen Menu (F1)

- **Resume Game:** Return to the running cartridge.
- **Browse Games (`/roms`):** Navigate `SD:/roms`, `SD:/`, and up to 3 hot-pluggable USB sticks (`USB:/`, `USB2:/`, `USB3:/`). Supports `.a26`, `.bin`, `.rom`, and `.zip`.
- **Console Reset / Console Select:** Pulses the 2600 Reset or Select switch for 12 frames and returns to the game.
- **Save State / Load State:** Choose slot `0–9` with Left/Right and press Enter/A. States are saved to `SD:/states/<romname>.s0..s9`.
- **Controllers & Paddles:** Configure Port 1 & Port 2 GPIO modes (`Auto`, `Joystick`, `Paddles`), Paddle Sweep Range, Swap P1/P2 Ports, GPIO enable, and launch the **Live Controller & Paddle Test**.
- **Switches & Palette:** Switch between **Standard** and **Z26** TIA color palettes, TV Type (Color/B&W), and Left/Right Difficulty switches.
- **Video & Display:** Toggle V3D 7.1 **CRT Shader**, **Smooth Scaling**, **CRT Curvature**, **VSync Lock**, and Pi 5 HDMI **Resolution** (`auto`, `1280x720`, `1920x1080`).
- **Audio Settings:** Choose **Audio Output** (`auto`, `hdmi`, `analog`) and **Volume** (`0–100%`).
- **Save Settings:** Persists all settings to `SD:/bm2600pad.cfg` (overrides `cmdline.txt`).
- **System / Reboot / Power Off:** Configure diagnostic logging (`Off`, `UART`, `File` → `/bm2600pad.log`), reboot, or cleanly shut down the Pi 5.

---

## 3. Configuration Options (`cmdline.txt` & `SD:/bm2600pad.cfg`)

Settings saved from the OSD menu to `SD:/bm2600pad.cfg` override options in `cmdline.txt`.

| Option | Default | Values / Description |
| :--- | :--- | :--- |
| `fast` | `true` | Runs Pi 5 ARM cores at full clock speed |
| `gpio_joysticks` | `1` (in `cmdline.txt`) | `1` enables both DE-9 GPIO joystick banks AND the UART3 RP2040 paddle receiver |
| `joy1_mode` | `auto` | Port 1 DE-9 mode: `auto`, `joystick`, or `paddles` |
| `joy2_mode` | `auto` | Port 2 DE-9 mode: `auto`, `joystick`, or `paddles` |
| `paddle_range` | `authentic` | Paddle full-scale resistance: `authentic` (1.0 MΩ), `wide` (1.4 MΩ), `tight` (850 kΩ) |
| `swap_ports` | `0` | `1` swaps Player 1 / Left and Player 2 / Right ports |
| `cart` | *(none)* | Optional path to auto-boot a specific ROM (e.g. `cart=/roms/Warlords.a26`) |
| `palette` | `standard` | TIA palette: `standard` or `z26` |
| `tv_color` | `1` | `1` = Color, `0` = Black & White |
| `left_diff_b` | `1` | `1` = Beginner (B), `0` = Advanced (A) |
| `right_diff_b` | `1` | `1` = Beginner (B), `0` = Advanced (A) |
| `crt_shader` | `0` | `1` enables V3D 7.1 GPU scanline/shadow-mask CRT shader |
| `smooth` | `0` | `1` enables smooth bilinear scaling |
| `crt_curvature` | `0` | `1` enables barrel curvature with `crt_shader=1` |
| `resolution` | `auto` | Pi 5 HDMI mode height: `auto`, `1280x720`, or `1920x1080` |
| `vsync` | `auto` | `auto`, `on`, or `off` |
| `scale` | `1.0` | Viewport zoom factor |
| `audio_out` | `auto` | `auto`, `hdmi`, or `analog` |
| `volume` | `100` | Master audio volume (`0–100`) |
| `audio_buffer_ms` | `40` | Target audio latency buffer in milliseconds (`20–150`) |
| `enable_logging` | `off` | `off`, `uart` (GPIO 14/15 @ 115200), or `file` (UART + `/bm2600pad.log`) |
