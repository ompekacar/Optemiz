@echo off
setlocal EnableExtensions

set "SCRIPT_DIR=%~dp0"
set "SCRIPT_PATH=%SCRIPT_DIR%Optemiz.ps1"
set "PS_EXE="
set "PS_MAJOR="

rem Prefer PowerShell 7+ if it is available on PATH.
for /f "delims=" %%P in ('where pwsh.exe 2^>nul') do if not defined PS_EXE set "PS_EXE=%%P"

rem Check the standard per-machine PowerShell 7 installation location.
if not defined PS_EXE if exist "%ProgramFiles%\PowerShell\7\pwsh.exe" set "PS_EXE=%ProgramFiles%\PowerShell\7\pwsh.exe"

rem Fall back to Windows PowerShell (normally version 5.1 on Windows 10/11).
if not defined PS_EXE set "PS_EXE=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"

if not exist "%SCRIPT_PATH%" (
    echo HATA: Optemiz.ps1 bulunamadi.
    echo Beklenen konum: "%SCRIPT_PATH%"
    pause
    exit /b 1
)

if not exist "%PS_EXE%" (
    echo HATA: PowerShell 5 veya daha yeni bir surum bulunamadi.
    pause
    exit /b 1
)

rem Confirm that the selected PowerShell is version 5 or newer.
for /f "delims=" %%V in ('"%PS_EXE%" -NoProfile -Command "$PSVersionTable.PSVersion.Major" 2^>nul') do set "PS_MAJOR=%%V"
if not defined PS_MAJOR (
    echo HATA: PowerShell surumu belirlenemedi.
    echo Secilen calistirici: "%PS_EXE%"
    pause
    exit /b 1
)
if %PS_MAJOR% LSS 5 (
    echo HATA: PowerShell 5 veya daha yeni bir surum gerekli. Bulunan ana surum: %PS_MAJOR%
    pause
    exit /b 1
)

set "OPTEMIZ_PS_EXE=%PS_EXE%"
set "OPTEMIZ_SCRIPT_PATH=%SCRIPT_PATH%"
set "OPTEMIZ_SCRIPT_DIR=%SCRIPT_DIR%"

echo Optemiz baslatiliyor...
echo PowerShell %PS_MAJOR%: "%PS_EXE%"
echo Lutfen Yonetici iznini onaylayin.

"%PS_EXE%" -NoProfile -ExecutionPolicy Bypass -Command "try { $argsLine = '-NoProfile -ExecutionPolicy Bypass -File "' + $env:OPTEMIZ_SCRIPT_PATH + '"'; $p = Start-Process -FilePath $env:OPTEMIZ_PS_EXE -ArgumentList $argsLine -WorkingDirectory $env:OPTEMIZ_SCRIPT_DIR -Verb RunAs -Wait -PassThru -ErrorAction Stop; exit $p.ExitCode } catch { Write-Host ('Baslatma hatasi: ' + $_.Exception.Message) -ForegroundColor Red; exit 1 }"

if errorlevel 1 (
    echo HATA: Baslatma basarisiz oldu veya Yonetici izni iptal edildi.
    pause
    exit /b 1
)

echo Optemiz kapatildi.
pause
endlocal
exit /b 0
