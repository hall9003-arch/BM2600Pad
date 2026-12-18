//
// kernel.h
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     https://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.
//
// BM2600Pad - Bare-metal Atari 2600 emulator for Raspberry Pi 5 with native
// GPIO joysticks and 4-paddle RP2040-Zero UART3 bridge.
// Based on BM800Pad / BMA800XL (Copyright (C) 2026 aminch) and RPIMultiEmu.
//

#ifndef BM2600PAD_KERNEL_H_
#define BM2600PAD_KERNEL_H_

#if !defined(RASPPI) || RASPPI != 5
#error "BM2600Pad supports Raspberry Pi 5 (Pi 5, Pi 500, Pi 500+) only."
#endif

#include <SDCard/emmc.h>
#include <circle/actled.h>
#include <circle/cputhrottle.h>
#include <circle/devicenameservice.h>
#include <circle/exceptionhandler.h>
#include <circle/gpiomanager.h>
#include <circle/gpiopin.h>
#include <circle/input/console.h>
#include <circle/input/mouse.h>
#include <circle/interrupt.h>
#include <circle/koptions.h>
#include <circle/logger.h>
#include <circle/memory.h>
#include <circle/multicore.h>
#include <circle/nulldevice.h>
#include <circle/sched/scheduler.h>
#include <circle/serial.h>
#include <circle/spinlock.h>
#include <circle/timer.h>
#include <circle/types.h>
#include <circle/usb/usbgamepad.h>
#include <circle/usb/usbhcidevice.h>
#include <circle/usb/usbkeyboard.h>
#include <fatfs/ff.h>

#include "av/sound.h"
#include "av/video.h"
#include "host.h"
#include "logging.h"
#include "options.h"
#include "v3d/crt.h"

#define MAX_KEYBOARDS 4
#define MAX_MICE 4

enum TShutdownMode { ShutdownNone, ShutdownHalt, ShutdownReboot };

// Runs the Atari 2600 (Stella) emulator on core 1 and ARM video workers on cores 2 & 3.
class CEmulatorCore : public CMultiCoreSupport {
public:
  CEmulatorCore(CMemorySystem *pMemorySystem);
  void Run(unsigned nCore) override;
  void Launch(void);

private:
  volatile bool m_bLaunch;
};

class CKernel {
public:
  CKernel(void);
  ~CKernel(void);

  bool Initialize(void);
  TShutdownMode Run(void);

  // Called (through host.h) from the emulator on core 1.
  int VideoInit(int width, int height, uint8_t **pixels, int *pitch);
  int VideoInitRgb565(int width, int height, uint16_t **pixels, int *pitch_bytes);
  void DisplaySize(int *width, int *height);
  bool DisplayMatchRate(double fps);
  bool DisplayResolutionChoice(void);
  void VideoSetView(int x, int y, int w, int h, double aspect);
  void VideoSetPalette(int index, uint32_t rgb);
  void VideoUpdatePalette(void);
  void VideoPresent(int wait_vsync);
  unsigned SoundOpen(unsigned freq, int channels, unsigned latency_frames);
  void SoundClose(void);
  unsigned SoundFreeFrames(void);
  unsigned SoundQueuedFrames(void);
  unsigned SoundChunkFrames(void);
  unsigned SoundMinBufferMs(void);
  void SoundWrite(const int16_t *samples, unsigned frames);
  int KeyEvent(int *usage, int *pressed);
  int KeyDown(int usage);
  unsigned KeyModifiers(void);
  int PadState(int pad);
  int PadInfo(int pad, struct host_pad_info *info);
  uint32_t PadButtons(int pad);
  int PadInput(int pad, struct host_pad_input *input);
  unsigned Mouse(int *dx, int *dy);
  unsigned USBStick(int n) const {
    return n >= 0 && n < HOST_USB_STICKS ? m_USBStick[n] : 0;
  }
  int GpioJoystick(int port);
  int GpioPaddle(int port, int paddle);
  double Time(void);
  void Reboot(void);
  void PowerOff(void);
  bool SetLogDestination(int destination);
  int GetLogDestination(void) const { return mLog.GetDestination(); }
  void DrainLog(void) { mLog.Drain(); }

  static CKernel *Get(void) { return s_pThis; }

private:
  static void KeyStatusHandlerRaw(unsigned char ucModifiers,
                                  const unsigned char RawKeys[6], void *pArg);
  static void KeyboardRemovedHandler(CDevice *pDevice, void *pContext);
  static void GamePadStatusHandler(unsigned nDeviceIndex,
                                   const TGamePadState *pState);
  static void GamePadRemovedHandler(CDevice *pDevice, void *pContext);
  static void MouseStatusHandler(unsigned nButtons, int nDisplacementX,
                                 int nDisplacementY, int nWheelMove,
                                 void *pArg);
  static void MouseRemovedHandler(CDevice *pDevice, void *pContext);
  static void USBStickRemovedHandler(CDevice *pDevice, void *pContext);

public:
  void UpdateUSBPlugAndPlay(void);

private:
  void SetupUSBKeyboards(void);
  void SetupUSBGamePads(void);
  void SetupUSBMice(void);
  void SetupUSBSticks(void);
  void SetupGPIOJoysticks(void);
  void SetupGPIOPaddles(void);
  void PollGPIOPaddles(void);
  void FeedGPIOPaddleBytes(const uint8_t *data, unsigned length);
  void PushKeyEvent(int usage, int pressed);
  void UpdateMergedKeys(void);

private:
  // Order matters: members are constructed in this order.
  CActLED mActLED;
  CKernelOptions mKernelOptions;
  Options mOptions;
  CDeviceNameService mDeviceNameService;
  CNullDevice mNullDevice;
  CExceptionHandler mExceptionHandler;
  CInterruptSystem mInterrupt;
  // UART0 (GPIO 14/15, Circle device 0) for 115,200 baud console logging.
  CSerialDevice mSerial;
  // UART3 (GPIO 8 TX / GPIO 9 RX, Circle device 3) for 921,600 baud binary
  // 4-paddle frames from the Waveshare RP2040-Zero ADC bridge.
  CSerialDevice mPaddleSerial;
  CLogDevice mLog;
  CTimer mTimer;
  CLogger mLogger;
  CScheduler mScheduler;
  CGPIOManager mGPIOManager;
  CCPUThrottle mCPUThrottle;
  CEMMCDevice mEMMC;
  FATFS mFileSystem;
  FATFS mUSBFileSystem[HOST_USB_STICKS];
  CUSBHCIDevice mUSBHCI;
  CConsole mConsole;
  CEmulatorCore mEmulatorCore;

  Pi4Video mVideo;
  Pi4Sound mPi4Sound;
  v3d::Gpu mGpu;
  v3d::Renderer mRenderer;
  v3d::Crt mCrt;

  // USB keyboards
  CUSBKeyboardDevice *m_pKeyboard[MAX_KEYBOARDS];
  unsigned m_KeyboardIndex[MAX_KEYBOARDS];
  unsigned char m_KeyboardModifiers[MAX_KEYBOARDS];
  unsigned char m_KeyboardKeys[MAX_KEYBOARDS][6];
  unsigned char m_KeyDown[256];
  unsigned char m_MergedModifiers;

  // Keyboard events queue (core 0 -> core 1)
  enum { KEY_QUEUE_SIZE = 128 };
  volatile unsigned m_KeyQueueHead;
  volatile unsigned m_KeyQueueTail;
  unsigned short m_KeyQueue[KEY_QUEUE_SIZE];

  // USB gamepads
  CUSBGamePadDevice *m_pGamePad[HOST_PADS];
  volatile int m_PadState[HOST_PADS];
  struct host_pad_info m_PadInfo[HOST_PADS];
  uint32_t m_PadButtons[HOST_PADS];
  struct host_pad_input m_PadInput[HOST_PADS];
  int m_PadAxisX[HOST_PADS];
  int m_PadAxisY[HOST_PADS];

  // USB mice
  CMouseDevice *m_pMouse[MAX_MICE];
  unsigned m_MouseIndex[MAX_MICE];
  unsigned m_MouseButtons[MAX_MICE];
  enum { MOUSE_HISTORY = 64 };
  struct TMouseReport {
    unsigned start, end;
    int x, y;
    int dx, dy;
  };
  TMouseReport m_MouseHistory[MOUSE_HISTORY];
  unsigned m_MouseReports = 0;
  unsigned m_MouseLastReport = 0;
  int m_MouseX = 0, m_MouseY = 0;
  int m_MouseReadX = 0, m_MouseReadY = 0;

  // USB sticks
  CDevice *m_pUSBStick[HOST_USB_STICKS];
  unsigned m_USBStickIndex[HOST_USB_STICKS];
  volatile unsigned m_USBStick[HOST_USB_STICKS];
  unsigned m_USBSticks;

  // Exact BM800Pad / BMC64 5-pin per port GPIO joysticks (Up, Down, Left, Right, Fire).
  bool m_bGPIOJoysticks;
  CGPIOPin *m_pJoyPins[2][5];

  // RP2040-Zero UART3 4-paddle bridge state (identical protocol to BM800Pad).
  bool m_bGPIOPaddles;
  unsigned m_PaddleParseState;
  uint8_t m_PaddleFrame[4];
  unsigned m_GpioPaddlesLastTicks;
  // Atomic snapshot written on core 0 and read on core 1:
  // bit 32 = valid packet received, bytes 0..3 = POT0..POT3 (0..228 or 0xFF).
  uint64_t m_GpioPaddlesPacked;

  CSpinLock m_Lock;

  static CKernel *s_pThis;
  bool mStarting = true;
  static void PanicHandler(void);
  friend void FlushStartupLog(void);
};

#endif
