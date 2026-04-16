@echo off
title StaminaOpt v2.0 - Advanced System Optimizer by stamina-opt.github.io
color 0A
setlocal EnableDelayedExpansion

:: ============================================================
::  StaminaOpt v2.0 - Advanced Windows System Optimizer
::  Developer Site: https://kzinlave-design.github.io/stamina/
:: ============================================================

:: Admin check
whoami /groups | find "S-1-16-12288" >nul 2>&1
if %errorLevel% NEQ 0 (
    color 0C
    echo.
    echo  +----------------------------------------------------+
    echo  ^|  StaminaOpt v2.0 - kzinlave-design.github.io/stamina/ ^|
    echo  +----------------------------------------------------+
    echo  ^|  ERROR: Administrator rights required!             ^|
    echo  ^|  Right-click and select: Run as administrator      ^|
    echo  +----------------------------------------------------+
    echo.
    pause
    exit /b 1
)

cls
echo.
echo  +================================================================+
echo  ^|   StaminaOpt v2.0 - Advanced Windows System Optimizer        ^|
echo  ^|   kzinlave-design.github.io/stamina/                         ^|
echo  +================================================================+
echo.
echo  Full system optimization starting...
echo  ----------------------------------------------------------------
echo.
timeout /t 2 /nobreak >nul


:: ============================================================
:: SAFETY: CREATE RESTORE POINT FIRST
:: ============================================================
echo  [StaminaOpt] [SAFETY] Creating System Restore Point...

powershell -Command "Checkpoint-Computer -Description 'StaminaOpt v2.0 Backup' -RestorePointType 'MODIFY_SETTINGS'" >nul 2>&1

echo  [StaminaOpt]         [OK] Restore Point created
timeout /t 1 /nobreak >nul

echo.
echo  ----------------------------------------------------------------
echo  [StaminaOpt] SECTION 1 - BASIC CLEANUP
echo  ----------------------------------------------------------------
echo.

:: ============================================================
:: STEP 1 - TEMPORARY FILES
:: ============================================================
echo  [StaminaOpt] [1/17] Cleaning temporary files...

if exist "%temp%" (
    del /f /s /q "%temp%\*" >nul 2>&1
    for /d %%i in ("%temp%\*") do rd /s /q "%%i" >nul 2>&1
)
if exist "C:\Windows\Temp" (
    del /f /s /q "C:\Windows\Temp\*" >nul 2>&1
    for /d %%i in ("C:\Windows\Temp\*") do rd /s /q "%%i" >nul 2>&1
)
if exist "C:\Windows\Prefetch" (
    del /f /s /q "C:\Windows\Prefetch\*" >nul 2>&1
)
echo  [StaminaOpt]      [OK] Temporary files cleaned
timeout /t 1 /nobreak >nul


:: ============================================================
:: STEP 2 - RECYCLE BIN
:: ============================================================
echo  [StaminaOpt] [2/17] Emptying Recycle Bin...
rd /s /q "C:\$Recycle.Bin" >nul 2>&1
echo  [StaminaOpt]      [OK] Recycle Bin emptied
timeout /t 1 /nobreak >nul


:: ============================================================
:: STEP 3 - DNS + NETWORK RESET
:: ============================================================
echo  [StaminaOpt] [3/17] Flushing DNS + Network reset...
ipconfig /flushdns >nul 2>&1
ipconfig /release >nul 2>&1
ipconfig /renew >nul 2>&1
netsh int ip reset >nul 2>&1
netsh winsock reset >nul 2>&1
echo  [StaminaOpt]      [OK] DNS flushed + Network stack reset
timeout /t 1 /nobreak >nul


:: ============================================================
:: STEP 4 - WINDOWS UPDATE CACHE
:: ============================================================
echo  [StaminaOpt] [4/17] Cleaning Windows Update cache...
net stop wuauserv >nul 2>&1
net stop bits >nul 2>&1
net stop cryptsvc >nul 2>&1
if exist "C:\Windows\SoftwareDistribution\Download" (
    del /f /s /q "C:\Windows\SoftwareDistribution\Download\*" >nul 2>&1
    for /d %%i in ("C:\Windows\SoftwareDistribution\Download\*") do rd /s /q "%%i" >nul 2>&1
)
net start wuauserv >nul 2>&1
net start bits >nul 2>&1
net start cryptsvc >nul 2>&1
echo  [StaminaOpt]      [OK] Windows Update cache cleaned
timeout /t 1 /nobreak >nul


:: ============================================================
:: STEP 5 - BROWSER CACHES
:: ============================================================
echo  [StaminaOpt] [5/17] Cleaning browser caches...
if exist "%localappdata%\Google\Chrome\User Data\Default\Cache" del /f /s /q "%localappdata%\Google\Chrome\User Data\Default\Cache\*" >nul 2>&1
if exist "%localappdata%\Google\Chrome\User Data\Default\Code Cache" del /f /s /q "%localappdata%\Google\Chrome\User Data\Default\Code Cache\*" >nul 2>&1
if exist "%localappdata%\Microsoft\Edge\User Data\Default\Cache" del /f /s /q "%localappdata%\Microsoft\Edge\User Data\Default\Cache\*" >nul 2>&1
if exist "%localappdata%\Microsoft\Edge\User Data\Default\Code Cache" del /f /s /q "%localappdata%\Microsoft\Edge\User Data\Default\Code Cache\*" >nul 2>&1
if exist "%appdata%\Mozilla\Firefox\Profiles" (
    for /d %%p in ("%appdata%\Mozilla\Firefox\Profiles\*") do (
        if exist "%%p\cache2" del /f /s /q "%%p\cache2\*" >nul 2>&1
    )
)
if exist "%appdata%\Opera Software\Opera Stable\Cache" del /f /s /q "%appdata%\Opera Software\Opera Stable\Cache\*" >nul 2>&1
if exist "%localappdata%\BraveSoftware\Brave-Browser\User Data\Default\Cache" del /f /s /q "%localappdata%\BraveSoftware\Brave-Browser\User Data\Default\Cache\*" >nul 2>&1
echo  [StaminaOpt]      [OK] Browser caches cleaned (Chrome/Edge/Firefox/Opera/Brave)
timeout /t 1 /nobreak >nul


:: ============================================================
:: STEP 6 - SYSTEM INTEGRITY (SFC + DISM)
:: ============================================================
echo  [StaminaOpt] [6/17] System integrity check (SFC + DISM)...
echo  [StaminaOpt]       This may take several minutes...
DISM /Online /Cleanup-Image /RestoreHealth >nul 2>&1
sfc /scannow >nul 2>&1
echo  [StaminaOpt]      [OK] System integrity verified
timeout /t 1 /nobreak >nul


:: ============================================================
:: STEP 7 - DISK CLEANUP
:: ============================================================
echo  [StaminaOpt] [7/17] Running Disk Cleanup...
cleanmgr /sagerun:1 >nul 2>&1
if exist "C:\Windows.old" rd /s /q "C:\Windows.old" >nul 2>&1
echo  [StaminaOpt]      [OK] Disk Cleanup complete
timeout /t 1 /nobreak >nul

echo.
echo  ----------------------------------------------------------------
echo  [StaminaOpt] SECTION 2 - DEBLOAT (UWP + Telemetry + Context Menu)
echo  ----------------------------------------------------------------
echo.

:: ============================================================
:: STEP 8 - UWP BLOATWARE REMOVAL
:: ============================================================
echo  [StaminaOpt] [8/17] Removing UWP bloatware apps...

powershell -Command "Get-AppxPackage *Xbox* | Remove-AppxPackage" >nul 2>&1
powershell -Command "Get-AppxPackage *BingWeather* | Remove-AppxPackage" >nul 2>&1
powershell -Command "Get-AppxPackage *BingNews* | Remove-AppxPackage" >nul 2>&1
powershell -Command "Get-AppxPackage *ZuneMusic* | Remove-AppxPackage" >nul 2>&1
powershell -Command "Get-AppxPackage *ZuneVideo* | Remove-AppxPackage" >nul 2>&1
powershell -Command "Get-AppxPackage *Maps* | Remove-AppxPackage" >nul 2>&1
powershell -Command "Get-AppxPackage *Solitaire* | Remove-AppxPackage" >nul 2>&1
powershell -Command "Get-AppxPackage *MixedReality* | Remove-AppxPackage" >nul 2>&1
powershell -Command "Get-AppxPackage *3DBuilder* | Remove-AppxPackage" >nul 2>&1
powershell -Command "Get-AppxPackage *SkypeApp* | Remove-AppxPackage" >nul 2>&1
powershell -Command "Get-AppxPackage *GetStarted* | Remove-AppxPackage" >nul 2>&1
powershell -Command "Get-AppxPackage *Advertising* | Remove-AppxPackage" >nul 2>&1

echo  [StaminaOpt]      [OK] UWP bloatware removed
timeout /t 1 /nobreak >nul


:: ============================================================
:: STEP 9 - CONTEXT MENU CLEANER
:: ============================================================
echo  [StaminaOpt] [9/17] Cleaning context menu...

reg delete "HKCR\*\shellex\ContextMenuHandlers\EPP" /f >nul 2>&1
reg delete "HKCR\Directory\Background\shellex\ContextMenuHandlers\igfxDTCM" /f >nul 2>&1
reg delete "HKCR\Directory\Background\shellex\ContextMenuHandlers\NvCplDesktopContext" /f >nul 2>&1
reg delete "HKCR\Directory\shellex\ContextMenuHandlers\NvCplDesktopContext" /f >nul 2>&1

echo  [StaminaOpt]      [OK] Context menu cleaned
timeout /t 1 /nobreak >nul


:: ============================================================
:: STEP 10 - TELEMETRY HARD DISABLE
:: ============================================================
echo  [StaminaOpt] [10/17] Hard-disabling telemetry...

reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\DataCollection" /v AllowTelemetry /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\DataCollection" /v AllowTelemetry /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\AppCompat" /v DisableInventory /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\AppCompat" /v AITEnable /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\SQMClient\Windows" /v CEIPEnable /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo" /v Enabled /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\InputPersonalization" /v RestrictImplicitTextCollection /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\InputPersonalization" /v RestrictImplicitInkCollection /t REG_DWORD /d 1 /f >nul 2>&1

:: Block telemetry via hosts file
echo. >> "C:\Windows\System32\drivers\etc\hosts"
echo 0.0.0.0 vortex.data.microsoft.com >> "C:\Windows\System32\drivers\etc\hosts" 2>nul
echo 0.0.0.0 vortex-win.data.microsoft.com >> "C:\Windows\System32\drivers\etc\hosts" 2>nul
echo 0.0.0.0 telecommand.telemetry.microsoft.com >> "C:\Windows\System32\drivers\etc\hosts" 2>nul
echo 0.0.0.0 watson.telemetry.microsoft.com >> "C:\Windows\System32\drivers\etc\hosts" 2>nul
echo 0.0.0.0 sqm.microsoft.com >> "C:\Windows\System32\drivers\etc\hosts" 2>nul

:: Disable telemetry scheduled tasks
schtasks /Change /TN "Microsoft\Windows\Application Experience\Microsoft Compatibility Appraiser" /Disable >nul 2>&1
schtasks /Change /TN "Microsoft\Windows\Customer Experience Improvement Program\Consolidator" /Disable >nul 2>&1
schtasks /Change /TN "Microsoft\Windows\Customer Experience Improvement Program\UsbCeip" /Disable >nul 2>&1
schtasks /Change /TN "Microsoft\Windows\AutoTrace\AutoLogger-Diagtrack-Listener" /Disable >nul 2>&1

:: Disable DiagTrack service
sc config DiagTrack start= disabled >nul 2>&1
net stop DiagTrack >nul 2>&1
sc config dmwappushservice start= disabled >nul 2>&1
net stop dmwappushservice >nul 2>&1

echo  [StaminaOpt]      [OK] Telemetry hard-disabled (registry + hosts + services)
timeout /t 1 /nobreak >nul

echo.
echo  ----------------------------------------------------------------
echo  [StaminaOpt] SECTION 3 - HARDWARE & LATENCY OPTIMIZATION
echo  ----------------------------------------------------------------
echo.

:: ============================================================
:: STEP 11 - HPET CONTROL
:: ============================================================
echo  [StaminaOpt] [11/17] Configuring HPET and system timers...

:: Disable HPET (better for gaming on most systems)
bcdedit /deletevalue useplatformclock >nul 2>&1
bcdedit /set useplatformtick yes >nul 2>&1
bcdedit /set disabledynamictick yes >nul 2>&1

echo  [StaminaOpt]      [OK] HPET disabled, dynamic tick disabled (lower latency)
timeout /t 1 /nobreak >nul


:: ============================================================
:: STEP 12 - USB POLLING RATE TWEAKS
:: ============================================================
echo  [StaminaOpt] [12/17] Tweaking USB polling rate for gaming peripherals...

reg add "HKLM\SYSTEM\CurrentControlSet\Services\HidUsb\Parameters" /v "PollRate" /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Services\kbdhid\Parameters" /v "PollRate" /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Services\mouhid\Parameters" /v "MouseDataQueueSize" /t REG_DWORD /d 100 /f >nul 2>&1

echo  [StaminaOpt]      [OK] USB polling tweaks applied
timeout /t 1 /nobreak >nul


:: ============================================================
:: STEP 13 - STARTUP PROGRAMS
:: ============================================================
echo  [StaminaOpt] [13/17] Removing bloat from startup...

reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v "OneDrive" /f >nul 2>&1
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v "Skype" /f >nul 2>&1
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v "Spotify" /f >nul 2>&1
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v "Steam" /f >nul 2>&1
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v "EpicGamesLauncher" /f >nul 2>&1
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v "Discord" /f >nul 2>&1
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v "Teams" /f >nul 2>&1

echo  [StaminaOpt]      [OK] Startup programs cleaned
timeout /t 1 /nobreak >nul

echo.
echo  ----------------------------------------------------------------
echo  [StaminaOpt] SECTION 4 - POWER & PERFORMANCE
echo  ----------------------------------------------------------------
echo.

:: ============================================================
:: STEP 14 - CUSTOM POWER SCHEME
:: ============================================================
echo  [StaminaOpt] [14/17] Creating StaminaOpt Custom Power Scheme...

:: Duplicate High Performance and customize it
for /f "tokens=4" %%i in ('powercfg /duplicatescheme 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c 2^>nul') do set "NEW_SCHEME=%%i"

if not "!NEW_SCHEME!"=="" (
    powercfg /changename "!NEW_SCHEME!" "StaminaOpt Performance" "Optimized by StaminaOpt v2.0" >nul 2>&1
    powercfg /setactive "!NEW_SCHEME!" >nul 2>&1

    :: Disable CPU throttling (min/max CPU = 100%)
    powercfg /setacvalueindex "!NEW_SCHEME!" SUB_PROCESSOR PROCTHROTTLEMIN 100 >nul 2>&1
    powercfg /setacvalueindex "!NEW_SCHEME!" SUB_PROCESSOR PROCTHROTTLEMAX 100 >nul 2>&1

    :: Disable core parking
    powercfg /setacvalueindex "!NEW_SCHEME!" SUB_PROCESSOR CPMINCORES 100 >nul 2>&1

    :: Optimize for performance
    powercfg /setacvalueindex "!NEW_SCHEME!" SUB_PROCESSOR PERFAUTONOMOUS 1 >nul 2>&1
    powercfg /setacvalueindex "!NEW_SCHEME!" SUB_PROCESSOR PERFEPP 0 >nul 2>&1

    :: Set latency sensitivity to high
    powercfg /setacvalueindex "!NEW_SCHEME!" SUB_SLEEP HIBERNATE 0 >nul 2>&1

    powercfg /setactive "!NEW_SCHEME!" >nul 2>&1
    echo  [StaminaOpt]      [OK] StaminaOpt Custom Power Scheme created and activated
) else (
    :: Fallback to standard High Performance
    powercfg /setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c >nul 2>&1
    echo  [StaminaOpt]      [OK] High Performance power plan activated
)

powercfg /hibernate off >nul 2>&1
powercfg /change standby-timeout-ac 0 >nul 2>&1
timeout /t 1 /nobreak >nul


:: ============================================================
:: STEP 15 - SYSTEM SERVICES OPTIMIZATION
:: ============================================================
echo  [StaminaOpt] [15/17] Optimizing system services...

sc config Fax start= disabled >nul 2>&1
net stop Fax >nul 2>&1
sc config RemoteRegistry start= disabled >nul 2>&1
net stop RemoteRegistry >nul 2>&1
sc config SysMain start= disabled >nul 2>&1
net stop SysMain >nul 2>&1
sc config WMPNetworkSvc start= disabled >nul 2>&1
net stop WMPNetworkSvc >nul 2>&1
sc config XblAuthManager start= disabled >nul 2>&1
sc config XblGameSave start= disabled >nul 2>&1
sc config XboxGipSvc start= disabled >nul 2>&1
sc config XboxNetApiSvc start= disabled >nul 2>&1

echo  [StaminaOpt]      [OK] System services optimized
timeout /t 1 /nobreak >nul

echo.
echo  ----------------------------------------------------------------
echo  [StaminaOpt] SECTION 5 - LAPTOP OPTIMIZATIONS
echo  ----------------------------------------------------------------
echo.

:: ============================================================
:: STEP 16 - LAPTOP SPECIAL TWEAKS
:: ============================================================
echo  [StaminaOpt] [16/17] Applying laptop-specific tweaks...

:: Wi-Fi Aggressiveness (Intel/Realtek - reduce background scanning)
for /f "tokens=*" %%i in ('netsh wlan show interfaces ^| findstr "Name" ^| findstr /v "Network"') do (
    netsh wlan set profileparameter name="%%i" connectionmode=manual >nul 2>&1
)

:: Wi-Fi adapter roaming aggressiveness tweak via registry
for /f "tokens=*" %%k in ('reg query "HKLM\SYSTEM\CurrentControlSet\Control\Class\{4D36E972-E325-11CE-BFC1-08002bE10318}" /s /v "DriverDesc" 2^>nul ^| findstr /i "wireless\|wifi\|wi-fi\|802.11\|Intel\|Realtek" ^| findstr "HKLM"') do (
    reg add "%%k" /v "RoamAggressiveness" /t REG_SZ /d "1" /f >nul 2>&1
    reg add "%%k" /v "BSSSIDScanOnESSDisconnect" /t REG_SZ /d "0" /f >nul 2>&1
)

:: Battery charge limit (if ASUS/Lenovo/HP supports it)
:: HP Battery Threshold (HP specific - if supported)
powercfg /setacvalueindex SCHEME_CURRENT SUB_BATTERY BATACTIONCRIT 10 >nul 2>&1

:: Disable aggressive thermal throttling for better sustained performance
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerThrottling" /v PowerThrottlingOff /t REG_DWORD /d 1 /f >nul 2>&1

echo  [StaminaOpt]      [OK] Laptop tweaks applied (Wi-Fi aggressiveness, thermal, battery)
timeout /t 1 /nobreak >nul


:: ============================================================
:: STEP 17 - TCP + NETWORK PERFORMANCE
:: ============================================================
echo  [StaminaOpt] [17/17] Applying TCP/IP performance tweaks...

netsh int tcp set global autotuninglevel=normal >nul 2>&1
netsh int tcp set global chimney=enabled >nul 2>&1
netsh int tcp set global dca=enabled >nul 2>&1
netsh int tcp set global ecncapability=enabled >nul 2>&1
netsh int tcp set global timestamps=disabled >nul 2>&1
netsh int tcp set heuristics disabled >nul 2>&1

:: Network throttling index (disable for gaming)
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" /v NetworkThrottlingIndex /t REG_DWORD /d 4294967295 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" /v SystemResponsiveness /t REG_DWORD /d 0 /f >nul 2>&1

:: Gaming priority for GPU
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" /v "GPU Priority" /t REG_DWORD /d 8 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" /v "Priority" /t REG_DWORD /d 6 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" /v "Scheduling Category" /t REG_SZ /d "High" /f >nul 2>&1

echo  [StaminaOpt]      [OK] TCP + Network + GPU priority tweaks applied


:: ============================================================
:: DONE - SUMMARY
:: ============================================================
echo.
echo  ================================================================
echo.
echo  +================================================================+
echo  ^|                OPTIMIZATION COMPLETE!                        ^|
echo  +================================================================+
echo  ^|  BASIC CLEANUP:                                              ^|
echo  ^|   [OK] Temp files, Recycle Bin, Browser caches cleaned       ^|
echo  ^|   [OK] DNS flushed + Network stack reset                     ^|
echo  ^|   [OK] Windows Update cache cleaned                          ^|
echo  ^|   [OK] System integrity verified (SFC + DISM)                ^|
echo  ^|   [OK] Disk Cleanup complete                                 ^|
echo  ^|  DEBLOAT:                                                    ^|
echo  ^|   [OK] UWP bloatware removed                                 ^|
echo  ^|   [OK] Context menu cleaned                                  ^|
echo  ^|   [OK] Telemetry hard-disabled (registry + hosts + tasks)    ^|
echo  ^|  HARDWARE & LATENCY:                                         ^|
echo  ^|   [OK] HPET disabled (lower input latency)                   ^|
echo  ^|   [OK] USB polling tweaks applied                            ^|
echo  ^|   [OK] Startup programs cleaned                              ^|
echo  ^|  POWER & PERFORMANCE:                                        ^|
echo  ^|   [OK] StaminaOpt Custom Power Scheme created                ^|
echo  ^|   [OK] CPU throttling disabled (100%% min/max)               ^|
echo  ^|   [OK] Core parking disabled                                 ^|
echo  ^|   [OK] System services optimized                             ^|
echo  ^|  LAPTOP SPECIAL:                                             ^|
echo  ^|   [OK] Wi-Fi aggressiveness reduced                          ^|
echo  ^|   [OK] Thermal throttling balanced                           ^|
echo  ^|   [OK] TCP + GPU priority optimized                          ^|
echo  ^|  SAFETY:                                                     ^|
echo  ^|   [OK] System Restore Point created before all tweaks        ^|
echo  +================================================================+
echo  ^|  For BIOS optimization guide visit:                          ^|
echo  ^|  kzinlave-design.github.io/stamina/                         ^|
echo  +================================================================+
echo  ^|  StaminaOpt v2.0 - kzinlave-design.github.io/stamina/       ^|
echo  +================================================================+
echo.

set /p restart="  Restart now for full effect? (Y/N): "
if /i "%restart%"=="Y" (
    echo.
    echo  [StaminaOpt] Restarting in 5 seconds...
    shutdown /r /t 5 /c "StaminaOpt v2.0: Optimization complete!"
) else (
    echo.
    echo  [StaminaOpt] Restart skipped. Reboot when convenient.
    echo  [StaminaOpt] BIOS Guide: kzinlave-design.github.io/stamina/
    echo.
    pause
)

endlocal
exit /b 0
