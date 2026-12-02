@echo off
setlocal EnableDelayedExpansion
:: ============================================
:: Jailbreak Studio - Windows MAS Auto Activator
:: Fixed version + Deactivation
:: ============================================

:: -------- Auto-request admin rights --------
>nul 2>&1 "%SYSTEMROOT%\system32\cacls.exe" "%SYSTEMROOT%\system32\config\system"
if '%errorlevel%' NEQ '0' (
    echo Requesting administrative privileges...
    goto UACPrompt
) else ( goto gotAdmin )

:UACPrompt
    echo Set UAC = CreateObject^("Shell.Application"^) > "%temp%\getadmin.vbs"
    echo UAC.ShellExecute "%~s0", "", "", "runas", 1 >> "%temp%\getadmin.vbs"
    "%temp%\getadmin.vbs"
    del "%temp%\getadmin.vbs"
    exit /B

:gotAdmin
    if exist "%temp%\getadmin.vbs" ( del "%temp%\getadmin.vbs" )
    pushd "%CD%"
    CD /D "%~dp0"

:: -------- ANSI color codes --------
for /F %%A in ('echo prompt $E ^| cmd') do set "ESC=%%A"
set "RED=%ESC%[91m"
set "GREEN=%ESC%[92m"
set "YELLOW=%ESC%[93m"
set "CYAN=%ESC%[96m"
set "RESET=%ESC%[0m"

:: -------- Header --------
cls
echo.
echo %CYAN%################################%RESET%
echo %CYAN%#                              #%RESET%
echo %CYAN%#      jailbreak studio        #%RESET%
echo %CYAN%#   Windows MAS Activator      #%RESET%
echo %CYAN%#                              #%RESET%
echo %CYAN%################################%RESET%
echo.

:: -------- Detect system info (reg query, no wmic) --------
echo %YELLOW%[*] Detecting system information...%RESET%

for /f "tokens=2*" %%a in ('reg query "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion" /v ProductName 2^>nul ^| find "ProductName"') do set "OSNAME=%%b"
for /f "tokens=2*" %%a in ('reg query "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion" /v DisplayVersion 2^>nul ^| find "DisplayVersion"') do set "OSVER=%%b"
for /f "tokens=2*" %%a in ('reg query "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion" /v CurrentBuildNumber 2^>nul ^| find "CurrentBuildNumber"') do set "BUILD=%%b"

if "%OSNAME%"=="" set "OSNAME=Unknown"
if "%OSVER%"=="" set "OSVER=Unknown"
if "%BUILD%"=="" set "BUILD=0"

:: Trim spaces from BUILD
set "BUILD=%BUILD: =%"

echo     OS: %OSNAME%
echo     Version: %OSVER%
echo     Build: %BUILD%
echo.

:: Check Windows 10/11 (Build >= 10240)
set "WIN10PLUS=0"
if %BUILD% GEQ 10240 set "WIN10PLUS=1"

:: -------- Menu --------
:MENU
echo %YELLOW%[*] Please select an option:%RESET%
echo.
echo     [1] HWID Activation (Permanent, Windows 10/11)
echo     [2] KMS Activation (180 days, all versions)
echo     [3] Check Activation Status
echo     [4] Show Key ^& Activation Info
echo     [5] Deactivate Windows
echo     [0] Exit
echo.
set /p "CHOICE=Enter your choice (0-5): "

if "%CHOICE%"=="1" goto HWID
if "%CHOICE%"=="2" goto KMS
if "%CHOICE%"=="3" goto CHECK
if "%CHOICE%"=="4" goto SHOWINFO
if "%CHOICE%"=="5" goto DEACTIVATE
if "%CHOICE%"=="0" goto EXIT
goto MENU_ERROR

:: -------- HWID Activation --------
:HWID
cls
echo.
echo %YELLOW%[*] Starting HWID Activation...%RESET%
echo.
if "%WIN10PLUS%"=="0" (
    echo %RED%ERROR: HWID activation is only supported on Windows 10/11.%RESET%
    echo %YELLOW%Please use KMS activation instead.%RESET%
    echo.
    pause
    goto MENU
)

echo     [Step 1/3] Connecting to MAS server...
echo     [Step 2/3] Downloading activation script...
echo     [Step 3/3] Executing HWID activation...
echo.

powershell -ExecutionPolicy Bypass -Command "& ([ScriptBlock]::Create((irm https://get.activated.win))) /HWID" > "%temp%\mas_log.txt" 2>&1

findstr /i /c:"permanently activated" "%temp%\mas_log.txt" >nul
if %errorlevel%==0 (
    echo.
    echo %GREEN%################################%RESET%
    echo %GREEN%#                              #%RESET%
    echo %GREEN%#     SUCCESS ACTIVATED        #%RESET%
    echo %GREEN%#                              #%RESET%
    echo %GREEN%################################%RESET%
    echo.
    echo %GREEN%Press any key to exit...%RESET%
    pause >nul
    del "%temp%\mas_log.txt" 2>nul
    goto EXIT
) else (
    echo.
    echo %RED%ERROR: Activation failed or output not recognized.%RESET%
    echo %YELLOW%Log file: %temp%\mas_log.txt%RESET%
    echo.
    type "%temp%\mas_log.txt"
    echo.
    echo %RED%Press any key to return to menu...%RESET%
    pause >nul
    goto MENU
)

:: -------- KMS Activation --------
:KMS
cls
echo.
echo %YELLOW%[*] Starting KMS Activation...%RESET%
echo.
echo     [Step 1/3] Connecting to MAS server...
echo     [Step 2/3] Downloading activation script...
echo     [Step 3/3] Executing KMS activation...
echo.

powershell -ExecutionPolicy Bypass -Command "& ([ScriptBlock]::Create((irm https://get.activated.win))) /K-Windows" > "%temp%\mas_kms_log.txt" 2>&1

findstr /i /c:"activated" "%temp%\mas_kms_log.txt" >nul
if %errorlevel%==0 (
    echo.
    echo %GREEN%################################%RESET%
    echo %GREEN%#     SUCCESS ACTIVATED        #%RESET%
    echo %GREEN%################################%RESET%
    echo.
    echo %GREEN%Press any key to exit...%RESET%
    pause >nul
    del "%temp%\mas_kms_log.txt" 2>nul
    goto EXIT
) else (
    echo.
    echo %RED%ERROR: KMS activation failed.%RESET%
    type "%temp%\mas_kms_log.txt"
    echo.
    pause
    goto MENU
)

:: -------- Check Activation Status --------
:CHECK
cls
echo.
echo %YELLOW%[*] Checking activation status...%RESET%
echo.
cscript //nologo %windir%\system32\slmgr.vbs /xpr
echo.
pause
goto MENU

:: -------- Show Key & Activation Info --------
:SHOWINFO
cls
echo.
echo %YELLOW%[*] Retrieving activation details...%RESET%
echo.

set "PARTIALKEY=N/A"
set "CHANNEL=N/A"
set "EXPIRE=Unknown"
set "SOURCE=Unknown"

for /f "tokens=2 delims=:" %%a in ('cscript //nologo %windir%\system32\slmgr.vbs /dlv ^| findstr /i /c:"Partial Product Key"') do set "PARTIALKEY=%%a"
for /f "tokens=2 delims=:" %%a in ('cscript //nologo %windir%\system32\slmgr.vbs /dlv ^| findstr /i /c:"Product Key Channel"') do set "CHANNEL=%%a"

:: Safe trim: only strip leading space if value is not N/A
if not "%PARTIALKEY%"=="N/A" (
    set "PARTIALKEY=%PARTIALKEY:~1%"
)
if not "%CHANNEL%"=="N/A" (
    set "CHANNEL=%CHANNEL:~1%"
)

for /f "tokens=*" %%a in ('cscript //nologo %windir%\system32\slmgr.vbs /xpr ^| findstr /i /c:"expire" /c:"permanent"') do set "EXPIRE=%%a"

:: Infer source from channel
echo %CHANNEL% | findstr /i /c:"KMSCLIENT" >nul && set "SOURCE=KMS (volume client, likely MAS KMS)"
echo %CHANNEL% | findstr /i /c:"MAK" >nul && set "SOURCE=MAK (Volume, possibly MAS or corporate)"
echo %CHANNEL% | findstr /i /c:"Retail" >nul && set "SOURCE=Retail / Digital License (could be MAS HWID or purchased)"
echo %CHANNEL% | findstr /i /c:"OEM" >nul && set "SOURCE=OEM (pre-installed by manufacturer)"

echo %CYAN%========================================%RESET%
echo %CYAN%  ACTIVATION INFORMATION%RESET%
echo %CYAN%========================================%RESET%
echo.
echo   Partial Product Key : %YELLOW%%PARTIALKEY%%RESET%
echo   Product Key Channel : %CHANNEL%
echo   Interpreted Source  : %SOURCE%
echo   Expiration / Status : %EXPIRE%
echo.
echo %YELLOW%Note:%%RESET% Full product key is not stored by Windows for
echo digital licenses. "Source" is inferred from the channel type.
echo.
pause
goto MENU

:: -------- Deactivate Windows --------
:DEACTIVATE
cls
echo.
echo %YELLOW%[*] Deactivation Warning%RESET%
echo.
echo   This will attempt to remove the CURRENT product key from
echo   this Windows installation.
echo.
echo   %RED%IMPORTANT:%RESET%
echo   - For KMS activation: This usually works (removes KMS client key).
echo   - For HWID (Digital License): You CANNOT permanently remove it.
echo     Windows will re-activate automatically when online because the
echo     license is tied to your hardware on Microsoft servers.[citation:1]
echo   - For OEM (BIOS key): The key stays in firmware. slmgr cannot remove it.
echo.
echo   Continue with deactivation? (y/n)
set /p "CONFIRM=Exactly deactivate? y/n: "

if /i not "%CONFIRM%"=="y" (
    echo.
    echo %YELLOW%Deactivation cancelled.%RESET%
    timeout /t 1 >nul
    goto MENU
)

echo.
echo %YELLOW%[*] Removing product key...%RESET%
cscript //nologo %windir%\system32\slmgr.vbs /upk
echo.

echo %YELLOW%[*] Clearing key from registry...%RESET%
cscript //nologo %windir%\system32\slmgr.vbs /cpky
echo.

echo %YELLOW%[*] Attempting MAS KMS uninstall (if present)...%RESET%
powershell -ExecutionPolicy Bypass -Command "& ([ScriptBlock]::Create((irm https://get.activated.win))) /K-Uninstall" > "%temp%\mas_deact_log.txt" 2>&1

findstr /i /c:"uninstalled" /c:"success" /c:"removed" "%temp%\mas_deact_log.txt" >nul
if %errorlevel%==0 (
    echo %GREEN%[+] KMS components removed (if they existed).%RESET%
) else (
    echo %YELLOW%[!] KMS uninstall output not recognized or nothing to remove.%RESET%
)

del "%temp%\mas_deact_log.txt" 2>nul
echo.

echo %CYAN%========================================%RESET%
echo %CYAN%  DEACTIVATION RESULT%RESET%
echo %CYAN%========================================%RESET%
echo.
echo   Local key removal commands executed.
echo   Current status:
cscript //nologo %windir%\system32\slmgr.vbs /xpr
echo.
echo %YELLOW%NOTE: If Windows was HWID-activated, it may re-activate%RESET%
echo %YELLOW%automatically after reboot and internet connection.[citation:1]%RESET%
echo.
echo %YELLOW%A reboot is recommended.%RESET%
pause
goto MENU

:: -------- Exit --------
:EXIT
echo.
echo %GREEN%Goodbye.%RESET%
popd
exit /b 0

:: -------- Menu Error --------
:MENU_ERROR
echo %RED%Invalid choice. Please try again.%RESET%
timeout /t 2 >nul
goto MENU
