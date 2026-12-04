@echo off
setlocal

set "SCRIPT_DIR=%~dp0"
set "SCRIPT_PATH=%SCRIPT_DIR%Optemiz.ps1"
set "PS_EXE="

rem Prefer PowerShell 7 (pwsh.exe) when installed and available on PATH.
for /f "delims=" %%P in ('where pwsh.exe 2^>nul') do if not defined PS_EXE set "PS_EXE=%%P"

rem Also check the standard PowerShell 7 installation folder.
if not defined PS_EXE if exist "%ProgramFiles%\PowerShell\7\pwsh.exe" set "PS_EXE=%ProgramFiles%\PowerShell\7\pwsh.exe"

rem Fall back to Windows PowerShell 5.1 if PowerShell 7 is unavailable.
if not defined PS_EXE set "PS_EXE=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"

if not exist "%SCRIPT_PATH%" (
    echo HATA: Optemiz.ps1 bulunamadi.
    echo Beklenen konum: "%SCRIPT_PATH%"
    pause
    exit /b 1
)

if not exist "%PS_EXE%" (
    echo HATA: PowerShell calistiricisi bulunamadi: "%PS_EXE%"
    pause
    exit /b 1
)

set "OPTEMIZ_PS_EXE=%PS_EXE%"
set "OPTEMIZ_SCRIPT_PATH=%SCRIPT_PATH%"
set "OPTEMIZ_SCRIPT_DIR=%SCRIPT_DIR%"

echo Optemiz baslatiliyor.
echo PowerShell: "%PS_EXE%"
echo Lutfen Yonetici iznini onaylayin.

"%PS_EXE%" -NoProfile -ExecutionPolicy Bypass -Command "try { $scriptArg = '"' + $env:OPTEMIZ_SCRIPT_PATH + '"'; $p = Start-Process -FilePath $env:OPTEMIZ_PS_EXE -ArgumentList @('-NoProfile','-ExecutionPolicy','Bypass','-File',$scriptArg) -WorkingDirectory $env:OPTEMIZ_SCRIPT_DIR -Verb RunAs -Wait -PassThru -ErrorAction Stop; exit $p.ExitCode } catch { Write-Host ('Baslatma hatasi: ' + $_.Exception.Message) -ForegroundColor Red; exit 1 }"

if errorlevel 1 (
    echo HATA: Baslatma basarisiz oldu. Yukaridaki PowerShell hata mesajini kontrol edin.
    pause
    exit /b 1
)

echo Optemiz kapatildi.
pause
endlocal
exit /b 0
