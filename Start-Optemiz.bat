@echo off
setlocal

set "SCRIPT_DIR=%~dp0"
set "SCRIPT_PATH=%SCRIPT_DIR%Optemiz.ps1"
set "PS_EXE=powershell.exe"

where pwsh.exe >nul 2>nul
if not errorlevel 1 set "PS_EXE=pwsh.exe"

if not exist "%SCRIPT_PATH%" (
    echo HATA: Optemiz.ps1 bulunamadi.
    echo Beklenen konum: "%SCRIPT_PATH%"
    pause
    exit /b 1
)

set "OPTEMIZ_PS_EXE=%PS_EXE"
set "OPTEMIZ_SCRIPT_PATH=%SCRIPT_PATH%"
set "OPTEMIZ_SCRIPT_DIR=%SCRIPT_DIR%"

echo Optemiz baslatiliyor. Lutfen Yonetici iznini onaylayin.
"%PS_EXE%" -NoProfile -ExecutionPolicy Bypass -Command "try { $p = Start-Process -FilePath $env:OPTEMIZ_PS_EXE -ArgumentList ('-NoProfile -ExecutionPolicy Bypass -File "' + $env:OPTEMIZ_SCRIPT_PATH + '"') -WorkingDirectory $env:OPTEMIZ_SCRIPT_DIR -Verb RunAs -Wait -PassThru -ErrorAction Stop; exit $p.ExitCode } catch { Write-Error $_; exit 1 }"

if errorlevel 1 (
    echo HATA: Baslatma basarisiz oldu veya yonetici izni iptal edildi.
    pause
    exit /b 1
)

echo Optemiz kapatildi.
pause
endlocal
exit /b 0
