@echo off
setlocal enabledelayedexpansion

:: --- CONFIGURATION ---
cd /d "C:\Users\Parthiv Dave\Downloads\scrcpy-win64-v3.3.4\scrcpy-win64-v3.3.4"

title Samsung DeX (Left-Ctrl Mode)
color 0B
cls

echo ========================================================
echo       SAMSUNG DeX CONNECTOR
echo ========================================================
echo.
echo [IMPORTANT] CONTROLS (Left Ctrl Mode):
echo --------------------------------------------------------
echo  [Left Ctrl] + [Tab] = Switch Apps (Works like Alt-Tab)
echo  [Left Ctrl] + [F]   = Toggle Full Screen
echo  [Left Ctrl] + [H]   = Home Screen
echo  [Left Ctrl] + [B]   = Back
echo --------------------------------------------------------
echo.

:: [STEP 1] USB CHECK (Priority - Silent)
adb devices | find "device" | find /v "5555" | find /v "List" >nul
if %errorlevel% EQU 0 (
    for /f "tokens=1" %%s in ('adb devices ^| find "device" ^| find /v "5555" ^| find /v "List"') do (
        set "TARGET=%%s"
        echo [SUCCESS] USB Device Detected (Serial: %%s)
        goto :LAUNCH_WIRED
    )
)

:: [STEP 2] EXISTING CONNECTION CHECK
for /f "tokens=1" %%a in ('adb devices ^| find "5555" ^| find "device"') do (
    set "TARGET=%%a"
    echo [SUCCESS] Resuming Session at %%a
    goto :LAUNCH_WIRELESS
)

:: [STEP 3] CONNECTION MENU
:INPUT_MENU
echo.
echo [INFO] No Device Found.
echo --------------------------------------------------------
echo  Type Phone IP (e.g., 192.168.1.5) and press ENTER
echo  (Or just press ENTER to attempt Auto-Detect)
echo --------------------------------------------------------
set "USER_IP="
set /p "USER_IP=>> IP Address: "

if "!USER_IP!"=="" goto :AUTO_DETECT

echo [CONNECT] Connecting to !USER_IP!...
adb connect !USER_IP!:5555
timeout /t 2 >nul

adb devices | find "!USER_IP!" | find "device" >nul
if %errorlevel% EQU 0 (
    set "TARGET=!USER_IP!:5555"
    goto :LAUNCH_WIRELESS
) else (
    echo [ERROR] Failed to connect to !USER_IP!
    echo         Check IP in Settings ^> About Phone ^> Status
    pause
    goto :INPUT_MENU
)

:AUTO_DETECT
echo [INFO] Auto-detecting Gateway...
for /f "tokens=3" %%a in ('route print ^| findstr "\<0.0.0.0\>"') do (
    set "GATEWAY_IP=%%a"
)
echo [INFO] Gateway: !GATEWAY_IP!
adb connect !GATEWAY_IP!:5555
timeout /t 2 >nul

for /f "tokens=1" %%a in ('adb devices ^| find "5555" ^| find "device"') do (
    set "TARGET=%%a"
    goto :LAUNCH_WIRELESS
)
echo [FAIL] Auto-detect failed.
goto :INPUT_MENU

:: ----------------------------------------------------------
:: LAUNCHERS (LEFT CTRL MAPPED)
:: ----------------------------------------------------------

:LAUNCH_WIRED
echo.
echo [LAUNCH] Starting Wired DeX...
:: Mapped to Left Control (--shortcut-mod=lctrl)
scrcpy -s !TARGET! --new-display=1920x1080/160 --fullscreen --stay-awake --window-title="Samsung DeX (Wired)" --video-codec=h265 -b 24M --max-fps=120 --audio-codec=raw --audio-buffer=10 --shortcut-mod=lctrl --keyboard=uhid
goto :EOF

:LAUNCH_WIRELESS
echo.
echo [LAUNCH] Starting Wireless DeX...
:: Mapped to Left Control (--shortcut-mod=lctrl)
scrcpy -s !TARGET! --new-display=1920x1080/160 --fullscreen --stay-awake --window-title="Samsung DeX (Wireless)" --video-codec=h265 -b 12M --max-fps=60 --audio-codec=aac --audio-buffer=80 --shortcut-mod=lctrl
goto :EOF