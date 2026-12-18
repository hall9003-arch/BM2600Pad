BM2600Pad — Bare-Metal Atari 2600 for Raspberry Pi 5 (Joysticks & 4 Paddles)
=============================================================================

Hardware: Raspberry Pi 5, Pi 500, and Pi 500+ (kernel_2712.img, 64-bit)
Core:     Stella Atari 2600 VCS emulator
Hardware: Compatible with the exact BM800Pad Dual DE-9 GPIO wiring &
          Waveshare RP2040-Zero firmware (bma800xl_rp2040_zero_paddles.uf2)

QUICK START
-----------
1. Copy all files in this archive to the root of a FAT32-formatted microSD card.
2. Place your Atari 2600 cartridges (.a26, .bin, .rom, .zip) in the /roms/
   folder (or on a FAT32 USB flash drive).
3. Plug in your Raspberry Pi 5 HDMI cable, USB keyboard/gamepad, and/or real
   Atari DE-9 joysticks & CX30 paddles (via the BM800Pad Dual DE-9 breadboard
   or HAT PCB with RP2040-Zero).
4. Power on. The ROM browser opens automatically.

GPIO JOYSTICKS & 4 PADDLES (ENABLED BY DEFAULT IN cmdline.txt)
--------------------------------------------------------------
  Port 1 (J1): GPIO 17(Up), 18(Dn), 27(Lt/Pad1A), 22(Rt/Pad1B), 23(Fire)
               RP2040 GP26(ADC0 -> POT0/INPT0), GP27(ADC1 -> POT1/INPT1)
  Port 2 (J2): GPIO  5(Up),  6(Dn), 12(Lt/Pad2A), 13(Rt/Pad2B), 19(Fire)
               RP2040 GP28(ADC2 -> POT2/INPT2), GP29(ADC3 -> POT3/INPT3)
  UART3 Data:  RP2040 GP0 (TX) -> 330 Ohm -> RPi5 Pin 21 (GPIO 9 / RXD3) @ 921600

  Auto-Detection (joy1_mode=auto joy2_mode=auto) automatically switches each
  port between Joystick and Paddles as you plug them in. Open F1 -> Controllers
  & Paddles -> Controller & Paddle Test to inspect live joystick & POT values.

KEYS & GAMEPAD SHORTCUTS
------------------------
  F1 / Esc            : Open / close OSD Menu (Gamepad: Select+Start or Home)
  F2                  : Console Reset / Start Game (Gamepad: Start)
  F3                  : Console Select / Game Mode (Gamepad: Select)
  F4                  : TV Type (Color / B&W)
  F5 / F6             : Left / Right Difficulty (B Novice / A Pro)
  F7 / F8             : Quick Save / Quick Load State (Gamepad: Select+R / L)
  F12                 : Hard Reset
  Arrows + Z/Space    : Player 1 Joystick + Fire
  W A S D + F         : Player 2 Joystick + Fire

Saved settings are written to /bm2600pad.cfg (overrides cmdline.txt).
Save states are stored in /states/.
Licence: GNU GPL v3.0 (see LICENSE.txt and /licenses/).
