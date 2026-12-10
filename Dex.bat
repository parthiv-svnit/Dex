@echo off
setlocal EnableExtensions EnableDelayedExpansion

:: ==========================================================
:: CONFIGURATION
:: ==========================================================
set "SCRCPY_DIR=C:\Users\Parthiv Dave\Downloads\scrcpy-win64-v3.3.4\scrcpy-win64-v3.3.4"
set "PORT=5555"

:: 1 = normal window with Minimize / Maximize / Close buttons
:: 0 = start in full screen (Left Ctrl + F toggles either way)
set "WINDOWED=1"

:: Leave empty to match your PC monitor automatically,
:: or force a size, e.g. 1920x1080
set "DEX_RES="
:: Leave empty for automatic. Higher = bigger icons/text in DeX.
set "DEX_DPI="

:: Video codec: h264 = lowest lag, h265 = better quality per Mbps
set "CODEC=h264"
set "WIRED_BITRATE=40M"
set "WIFI_BITRATE=20M"
set "MAX_FPS=60"

title Samsung DeX (Left-Ctrl Mode)
color 0B
cls

if not exist "%SCRCPY_DIR%\scrcpy.exe" (
    echo [ERROR] scrcpy.exe not found in:
    echo         !SCRCPY_DIR!
    echo         Edit SCRCPY_DIR at the top of this file.
    pause
    exit /b 1
)
cd /d "%SCRCPY_DIR%"

echo ========================================================
echo       SAMSUNG DeX CONNECTOR  (mark-3)
echo ========================================================
echo.
echo  CONTROLS (Left Ctrl = scrcpy shortcut key):
echo --------------------------------------------------------
echo  [Left Ctrl] + [S]   = Recent Apps
echo  [Left Ctrl] + [F]   = Toggle Full Screen / Window
echo  [Left Ctrl] + [H]   = Home
echo  [Left Ctrl] + [B]   = Back
echo  [Right Ctrl]        = Normal Ctrl for the phone (Ctrl+C...)
echo --------------------------------------------------------
echo.

adb start-server >nul 2>&1
call :PC_RESOLUTION

:: ==========================================================
:: DETECT USB (priority) OR EXISTING WIRELESS
:: ==========================================================
:DETECT
call :SCAN

if defined USB_DEV (
    set "TARGET=!USB_DEV!"
    echo [SUCCESS] USB device detected - Serial: !USB_DEV!
    goto :LAUNCH_WIRED
)
if defined WIFI_DEV (
    set "TARGET=!WIFI_DEV!"
    echo [SUCCESS] Resuming wireless session at !WIFI_DEV!
    goto :LAUNCH_WIRELESS
)
if defined UNAUTH (
    echo [WARN] Phone found but NOT authorized.
    echo        Unlock the phone and tap "Allow" on the USB debugging prompt, then press R.
)

:: ==========================================================
:: CONNECTION MENU
:: ==========================================================
:INPUT_MENU
echo.
echo [INFO] No device connected.
echo --------------------------------------------------------
echo  [W] Set up wireless (plug phone in via USB first)
echo  [R] Rescan for devices
echo  Or type the phone IP (e.g. 192.168.1.5) to connect
echo --------------------------------------------------------
set "USER_IP="
set /p "USER_IP=>> Choice/IP: "

if not defined USER_IP goto :INPUT_MENU
if /I "!USER_IP!"=="W" goto :INIT_WIRELESS
if /I "!USER_IP!"=="R" goto :DETECT

set "CONN=!USER_IP!"
if "!USER_IP::=!"=="!USER_IP!" set "CONN=!USER_IP!:%PORT%"

echo [CONNECT] Connecting to !CONN! ...
adb connect !CONN!
timeout /t 2 >nul

call :CHECK_CONN "!CONN!"
if defined TARGET goto :LAUNCH_WIRELESS

echo [ERROR] Could not connect to !CONN!
echo         Phone and PC must be on the same Wi-Fi, and you must run [W] first
echo         after every phone reboot.
pause
goto :INPUT_MENU

:: ==========================================================
:: WIRELESS SETUP (auto-detects phone IP and connects)
:: ==========================================================
:INIT_WIRELESS
echo.
echo [INFO] Looking for a USB-connected phone...
call :SCAN
if not defined USB_DEV (
    echo [ERROR] No USB device found. Plug in the phone and allow USB debugging.
    pause
    goto :INPUT_MENU
)

set "PHONE_IP="
for /f "tokens=2" %%i in ('adb -s %USB_DEV% shell ip -f inet addr show wlan0 2^>nul ^| find "inet"') do (
    for /f "delims=/" %%j in ("%%i") do set "PHONE_IP=%%j"
)

echo [INFO] Enabling wireless ADB on port %PORT% ...
adb -s %USB_DEV% tcpip %PORT%
timeout /t 3 >nul

if not defined PHONE_IP (
    echo [WARN] Could not read the phone's Wi-Fi IP. Is Wi-Fi turned on?
    echo        Find it in Settings - About phone - Status information,
    echo        then type it at the menu.
    pause
    goto :INPUT_MENU
)

echo [CONNECT] Connecting to %PHONE_IP%:%PORT% ...
adb connect %PHONE_IP%:%PORT%
timeout /t 2 >nul

call :CHECK_CONN "%PHONE_IP%:%PORT%"
if not defined TARGET (
    echo [ERROR] Wireless connect failed. Type the IP manually at the menu.
    pause
    goto :INPUT_MENU
)
echo [SUCCESS] Wireless ready at %TARGET% - you can UNPLUG the USB cable now.
goto :LAUNCH_WIRELESS

:: ==========================================================
:: LAUNCHERS
:: ==========================================================
:LAUNCH_WIRED
set "MODE=Wired"
set "OPTS=-b %WIRED_BITRATE% --audio-codec=raw --audio-buffer=20 --keyboard=uhid"
goto :RUN

:LAUNCH_WIRELESS
set "MODE=Wireless"
set "OPTS=-b %WIFI_BITRATE% --audio-codec=aac --audio-buffer=80"
goto :RUN

:RUN
call :CHECK_ONEUI

set "WINOPT=--fullscreen"
if "%WINDOWED%"=="1" set "WINOPT="

set "COMMON=-s "%TARGET%" --new-display=%DEX_RES%/%DEX_DPI% --stay-awake --shortcut-mod=lctrl --max-fps=%MAX_FPS% --video-buffer=0 --print-fps %WINOPT% --window-title="Samsung DeX (%MODE%)""

echo.
echo [LAUNCH] %MODE% DeX on %TARGET% at %DEX_RES%, %DEX_DPI% dpi, %CODEC%
echo          Real FPS is printed below while it runs.
scrcpy %COMMON% --video-codec=%CODEC% %OPTS%
if %errorlevel% EQU 1 (
    echo [WARN] Start failed with %CODEC%, retrying with default h264...
    scrcpy %COMMON% --video-codec=h264 %OPTS%
)
if errorlevel 1 (
    echo.
    echo [ERROR] scrcpy exited with an error - read the messages above.
    pause
)
exit /b

:: ==========================================================
:: HELPERS
:: ==========================================================
:SCAN
set "USB_DEV="
set "WIFI_DEV="
set "UNAUTH="
for /f "tokens=1,2" %%a in ('adb devices 2^>nul') do (
    if "%%b"=="device" call :CLASSIFY "%%a"
    if "%%b"=="unauthorized" set "UNAUTH=1"
)
exit /b

:CLASSIFY
echo %~1| findstr /c:":" /c:"_adb-tls" >nul
if errorlevel 1 (
    if not defined USB_DEV set "USB_DEV=%~1"
) else (
    if not defined WIFI_DEV set "WIFI_DEV=%~1"
)
exit /b

:CHECK_CONN
set "TARGET="
for /f "tokens=1,2" %%a in ('adb devices 2^>nul') do if "%%a"=="%~1" if "%%b"=="device" set "TARGET=%%a"
exit /b

:PC_RESOLUTION
:: Match the DeX desktop to the PC monitor so nothing gets stretched/blurred
if not defined DEX_RES (
    set "PC_W=" & set "PC_H="
    for /f "tokens=1,2" %%a in ('powershell -NoProfile -Command "$v=@(Get-CimInstance Win32_VideoController).Where({$_.CurrentHorizontalResolution})[0]; [string]$v.CurrentHorizontalResolution+[char]32+$v.CurrentVerticalResolution"') do (
        set "PC_W=%%a"
        set "PC_H=%%b"
    )
    if defined PC_H (
        set "DEX_RES=!PC_W!x!PC_H!"
    ) else (
        set "DEX_RES=1920x1080"
    )
)
if not defined DEX_DPI (
    for /f "tokens=2 delims=x" %%h in ("%DEX_RES%") do set /a DEX_DPI=%%h*4/27
)
exit /b

:CHECK_ONEUI
:: Real DeX (taskbar, window buttons, recents) only runs on a scrcpy
:: virtual display on One UI 8 or newer.
adb -s %TARGET% shell "p=$(getprop ro.build.version.oneui); [ ${p:-0} -ge 80000 ] && echo DEXOK" 2>nul | find "DEXOK" >nul
if errorlevel 1 (
    echo.
    echo [WARN] This phone is NOT on One UI 8+ ^(or it could not be detected^).
    echo        You will get a plain Android desktop, NOT real DeX:
    echo        no taskbar, no window buttons, no DeX recents.
    echo        Update the phone to One UI 8 to get full DeX in this window.
    timeout /t 6
)
exit /b
