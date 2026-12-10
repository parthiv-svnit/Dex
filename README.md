# Samsung DeX Connector for Windows (`Dex.bat`)

Use your Samsung Galaxy phone as a desktop computer on your Windows PC, over a USB cable or Wi-Fi.

The script is a one-click launcher for [scrcpy](https://github.com/Genymobile/scrcpy). It finds your phone, connects to it and creates a separate desktop screen on the phone. It then shows that screen in a window on your PC, which you control with your PC's keyboard and mouse. The phone's own screen stays free to use normally.

---

## Table of contents

1. [How it works](#how-it-works)
2. [Requirements](#requirements)
3. [One-time setup](#one-time-setup)
4. [Running it](#running-it)
5. [Controls](#controls)
6. [Configuration](#configuration)
7. [Wireless mode](#wireless-mode)
8. [Getting the full DeX experience](#getting-the-full-dex-experience)
9. [Using your phone as a trackpad](#using-your-phone-as-a-trackpad)
10. [Troubleshooting](#troubleshooting)
11. [Known limitations](#known-limitations)
12. [Changelog](#changelog)

---

## How it works

```
 Phone                                   PC
┌──────────────────────┐   USB / Wi-Fi   ┌──────────────────────────┐
│  Main screen (yours) │                 │                          │
│                      │   video+audio   │   "Samsung DeX" window   │
│  Virtual display ────┼────────────────►│   (scrcpy)               │
│  (DeX desktop)       │◄────────────────┼── keyboard + mouse       │
└──────────────────────┘     input       └──────────────────────────┘
```

1. **ADB** (Android Debug Bridge) talks to the phone over USB or Wi-Fi.
2. **scrcpy** creates a **virtual display** on the phone (`--new-display`), sized to match your PC monitor.
3. On **One UI 8 or newer**, Samsung DeX starts on that virtual display. You get the full DeX desktop: a taskbar, apps in resizable windows, and recent apps.
4. The display is encoded as H.264/H.265 video and streamed to the PC along with the phone's audio. Your keyboard and mouse input goes back to the phone.

---

## Requirements

| Item | Details |
|---|---|
| PC | Windows 10 or 11 |
| Phone | Samsung Galaxy. **One UI 8+ (Android 16) is needed for real DeX.** Older versions get a plain Android desktop instead (see [below](#getting-the-full-dex-experience)). |
| scrcpy | v3.3.4 or newer, Windows 64-bit zip. `adb.exe` is included in the zip. |
| Cable | A USB **data** cable (some cheap cables only charge) |
| Wi-Fi (optional) | Phone and PC on the **same network**. 5 GHz is strongly recommended. |

---

## One-time setup

### 1. Download scrcpy
1. Download `scrcpy-win64-vX.X.X.zip` from the scrcpy GitHub releases page.
2. Extract it to a folder, e.g.
   `C:\Users\<you>\Downloads\scrcpy-win64-v3.3.4\scrcpy-win64-v3.3.4`
3. Check that the folder contains `scrcpy.exe` and `adb.exe`.

### 2. Point the script at scrcpy
Open `Dex.bat` in Notepad and edit this line near the top:

```bat
set "SCRCPY_DIR=C:\Users\Parthiv Dave\Downloads\scrcpy-win64-v3.3.4\scrcpy-win64-v3.3.4"
```

Change it to the folder from step 1. Keep the quotes.

### 3. Turn on USB debugging on the phone
1. **Settings → About phone → Software information**. Tap **Build number** 7 times, then enter your PIN. "Developer mode has been turned on" appears.
2. **Settings → Developer options** → turn on **USB debugging**.
3. Plug the phone into the PC. When the phone asks **"Allow USB debugging?"**, tick **Always allow from this computer** and tap **Allow**.

### 4. (Recommended) Extra developer options
In **Settings → Developer options**:
- **Force activities to be resizable**: on. Apps that otherwise crash or refuse to open in DeX windows usually work with this.
- **Stay awake**: optional. The script already keeps the phone awake while it is connected.

---

## Running it

Double-click **`Dex.bat`**.

The script checks for a phone in this order:

1. **A phone connected by USB.** It starts the **wired** mode, which has the best quality and lowest lag.
2. **A phone already connected over Wi-Fi.** It resumes the **wireless** mode.
3. **Neither.** It shows a menu:

```
 [W] Set up wireless (plug phone in via USB first)
 [R] Rescan for devices
 Or type the phone IP (e.g. 192.168.1.5) to connect
```

| Input | What happens |
|---|---|
| `W` | Switches a USB-connected phone to wireless mode, finds its IP and connects automatically |
| `R` | Searches again (e.g. after you plug the phone in or tap "Allow") |
| An IP, e.g. `192.168.1.5` | Connects on port 5555. You can also type a port yourself: `192.168.1.5:5555` |

The black console window stays open while DeX runs. It shows the **actual FPS** and any errors. Closing the DeX window ends the session.

---

## Controls

**Left Ctrl** is the shortcut key for scrcpy.

| Keys | Action |
|---|---|
| `Left Ctrl` + `S` | Recent apps / switch apps |
| `Left Ctrl` + `H` | Home |
| `Left Ctrl` + `B` | Back |
| `Left Ctrl` + `F` | Toggle full screen ↔ window |
| `Left Ctrl` + `C` / `V` | Copy / paste between PC and phone |
| `Right Ctrl` + any key | A **normal** Ctrl shortcut sent to the phone (Ctrl+C, Ctrl+S, Ctrl+Z…) |
| Right mouse click | Back |
| Middle mouse click | Home |

> ⚠️ **Careful with Left Ctrl.** scrcpy keeps some Left Ctrl combinations for itself. **Left Ctrl + P presses the phone's power button** (locks the phone), and **Left Ctrl + O turns the phone screen off**. For everyday shortcuts inside apps, use **Right Ctrl**. If this gets in the way, change `--shortcut-mod=lctrl` to `--shortcut-mod=lalt` in the script.

---

## Configuration

All settings are at the top of the `.bat` file:

| Setting | Default | Meaning |
|---|---|---|
| `SCRCPY_DIR` | *(your path)* | Folder containing `scrcpy.exe` |
| `PORT` | `5555` | Port for wireless ADB |
| `WINDOWED` | `1` | `1` = normal window with Minimize / Maximize / Close; `0` = start full screen |
| `DEX_RES` | *(empty = auto)* | Size of the DeX desktop. Empty matches your PC monitor (recommended). Force a size with e.g. `1920x1080`. |
| `DEX_DPI` | *(empty = auto)* | Size of icons and text. Higher = bigger. Auto is about 160 at 1080p, 213 at 1440p and 320 at 4K. |
| `CODEC` | `h264` | `h264` = lowest lag and works on every phone. `h265` = better quality at the same bitrate. If the codec fails, the script retries with H.264. |
| `WIRED_BITRATE` | `40M` | Video bitrate over USB |
| `WIFI_BITRATE` | `20M` | Video bitrate over Wi-Fi |
| `MAX_FPS` | `60` | Frame-rate cap |

### Tuning tips
- **Picture looks blurry:** keep `DEX_RES` empty so it matches your monitor, and use full screen (`Left Ctrl + F`). In a smaller window the picture has to be shrunk, which softens text.
- **Everything is too small or too big:** change `DEX_DPI`, e.g. `200` or `240`.
- **Stutters or low FPS:** watch the FPS printed in the console. If it is well below 60, lower the bitrate (e.g. `30M` wired, `12M` wireless) or keep `CODEC=h264`. Phones also slow down when they get hot, so take the case off and avoid charging while it is in heavy use.
- **Raising `MAX_FPS` above 60 usually does nothing.** The virtual display and the phone's video encoder generally can't go faster.

---

## Wireless mode

### First time (and after every phone reboot)
1. Plug the phone in by USB.
2. Run the script. Close the DeX window if it opens, and run the script again, or start from the menu.
3. Press **`W`**. The script will:
   - read the phone's Wi-Fi IP
   - switch the phone to wireless ADB on port 5555
   - connect to it and start DeX.
4. Unplug the cable.

### Next times
As long as the phone **hasn't rebooted**, just run the script. It finds the existing wireless connection, or you type the IP at the menu.

### Tips
- Both devices must be on the **same Wi-Fi network**. Guest networks and some office networks block connections between devices.
- Use **5 GHz Wi-Fi**. 2.4 GHz will stutter however you set the bitrate.
- If you need the phone's IP: **Settings → About phone → Status information → IP address**.

---

## Getting the full DeX experience

| Feature | One UI 8+ | One UI 7 or older |
|---|---|---|
| DeX taskbar with open apps | ✅ | ❌ |
| Apps in windows with minimize / maximize / close | ✅ | ❌ |
| DeX recent apps | ✅ | ❌ (`Ctrl+S` may show nothing) |
| Desktop screen on PC, keyboard/mouse, audio, clipboard | ✅ | ✅ |

Samsung stopped supporting the official **DeX for PC** app from One UI 7. In **One UI 8**, DeX was rebuilt on Android's own Desktop Mode, which can run on a virtual display. That's why scrcpy can show real DeX again.

The script checks your One UI version on every launch. If you see:

```
[WARN] This phone is NOT on One UI 8+ (or it could not be detected).
```

you'll get a plain Android desktop. The taskbar, window buttons and DeX recents can't be added by a script. The only way to get them is to **update the phone to One UI 8** (Settings → Software update), if Samsung has released it for your model.

To check your version: **Settings → About phone → Software information → One UI version**.

---

## Using your phone as a trackpad

scrcpy itself can't turn the phone into a trackpad. Two options:

1. **KDE Connect** (free, works on any phone)
   - Install **KDE Connect** on the PC (Microsoft Store) and on the phone (Play Store).
   - Pair them on the same Wi-Fi.
   - On the phone, open the PC in KDE Connect → **Remote input**. The phone screen becomes a touchpad for the PC's mouse, which then controls the DeX window.
2. **DeX's own touchpad** (One UI 8+). Check the phone's notification panel while DeX is running for a touchpad option. It may not be available in this PC setup.

---

## Troubleshooting

| Problem | Fix |
|---|---|
| `[ERROR] scrcpy.exe not found` | Fix `SCRCPY_DIR` at the top of the script. |
| `Phone found but NOT authorized` | Unlock the phone, tap **Allow** on the USB-debugging prompt, then press `R`. No prompt? Unplug and replug, or in Developer options tap **Revoke USB debugging authorizations** and try again. |
| Phone not detected at all | Try another cable or port (it must be a data cable). Change the USB mode in the phone's notification panel to **File transfer**. Check that USB debugging is still on. |
| `Could not connect to <IP>` | Press `W` with the phone plugged in first (needed after every reboot). Check that both are on the same Wi-Fi, and check the IP. |
| `Could not read the phone's Wi-Fi IP` | Turn Wi-Fi on, then type the IP from **Settings → About phone → Status information**. |
| Black window / closes instantly | Read the error in the console window. Try `CODEC=h264`, and make sure scrcpy is v3.3.4 or newer. |
| No sound | Audio needs Android 11+. Close other apps that use the microphone or audio on the phone. |
| An app crashes or restarts when opened in DeX | An app can only run on one screen at a time, and moving it restarts it. **Close the app on the phone first**, then open it in DeX. Also turn on **Force activities to be resizable** (see setup). |
| Recent apps (`Left Ctrl + S`) shows nothing | Expected on One UI 7 or older. See [Getting the full DeX experience](#getting-the-full-dex-experience). |
| Left Ctrl + something locked the phone | That was `Left Ctrl + P` (power). Use **Right Ctrl** for normal shortcuts. |
| Laggy / low FPS | See [Tuning tips](#tuning-tips). Prefer USB, use 5 GHz Wi-Fi, keep the phone cool. |
| Typing doesn't work over Wi-Fi in some apps | Wired mode uses `--keyboard=uhid` (acts like a real keyboard). You can add it to the wireless options in the script too. |

---

## Known limitations

- Taskbar, window buttons and DeX recents need **One UI 8+**. They aren't available on older phones.
- Windows' **Alt+Tab** is caught by Windows and never reaches the phone. Use `Left Ctrl + S`.
- Some apps (banking, DRM video, some games) may refuse to show content on a virtual display, or show a black screen.
- Some apps don't support being resized and may restart or crash when moved between the phone and DeX.
- Wireless ADB turns off when the phone reboots. Press `W` again with the cable connected.
- The script has been checked for correctness but not tested on every phone/PC combination.

---
