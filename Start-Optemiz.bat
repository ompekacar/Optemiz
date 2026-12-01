@echo off
setlocal

set "SCRIPT_DIR=%~dp0"
set "SCRIPT_PATH=%SCRIPT_DIR%Optemiz.ps1"
set "PS_EXE=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"

if not exist "%SCRIPT_PATH%" (
    echo ERROR: Optemiz.ps1 was not found next to this launcher.
    echo Expected: "%SCRIPT_PATH%"
    pause
    exit /b 1
)

if not exist "%PS_EXE%" set "PS_EXE=powershell.exe"

"%PS_EXE%" -NoProfile -Command "if ($PSVersionTable.PSVersion.Major -lt 5) { exit 1 }"
if errorlevel 1 (
    echo ERROR: Windows PowerShell 5.1 or later is required.
    pause
    exit /b 1
)

set "OPTEMIZ_PS_EXE=%PS_EXE%"
set "OPTEMIZ_SCRIPT_PATH=%SCRIPT_PATH%"
set "OPTEMIZ_SCRIPT_DIR=%SCRIPT_DIR%"

echo Starting Optemiz v2.1.4 with Windows PowerShell. Approve the UAC prompt.
"%PS_EXE%" -NoProfile -ExecutionPolicy Bypass -Command "try { $p = Start-Process -FilePath $env:OPTEMIZ_PS_EXE -ArgumentList ('-NoProfile -ExecutionPolicy Bypass -File "' + $env:OPTEMIZ_SCRIPT_PATH + '"') -WorkingDirectory $env:OPTEMIZ_SCRIPT_DIR -Verb RunAs -Wait -PassThru; exit $p.ExitCode } catch { Write-Error $_; exit 1 }"

if errorlevel 1 (
    echo ERROR: Optemiz failed to start, failed during execution, or elevation was cancelled.
    pause
    exit /b 1
)

echo Optemiz v2.1.4 finished.
pause
endlocal
exit /b 0
