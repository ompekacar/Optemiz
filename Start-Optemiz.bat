@echo off
setlocal
chcp 65001 >nul
title Optemiz v2.1.4 - PowerShell 5+

echo.
echo ╔══════════════════════════════════════════════════════════════╗
echo ║              🚀 OPTEMIZ v2.1.4 - LAUNCHER                   ║
echo ║          Tam Otomatik Sistem Bakım Aracı                    ║
echo ╚══════════════════════════════════════════════════════════════╝
echo.

set "ScriptDir=%~dp0"
set "ScriptPath=%ScriptDir%Optemiz.ps1"

if not exist "%ScriptPath%" (
    echo ❌ HATA: Optemiz.ps1 dosyası bulunamadı!
    echo Lütfen Optemiz.ps1 dosyasının bu BAT dosyasıyla aynı klasörde olduğunu kontrol edin.
    echo.
    pause
    exit /b 1
)

:: Windows'un yerleşik PowerShell'ini kullan (pwsh varsa bile Windows PowerShell'i tercih et)
set "PSExec=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
if not exist "%PSExec%" set "PSExec=powershell.exe"

:: PowerShell 5 veya üzeri gereklidir
"%PSExec%" -NoProfile -Command "if ($PSVersionTable.PSVersion.Major -lt 5) { exit 1 }"
if errorlevel 1 (
    echo ❌ HATA: PowerShell 5 veya üzeri gerekli.
    echo Bulunan PowerShell sürümü bu program için desteklenmiyor.
    echo.
    pause
    exit /b 1
)

echo [✓] Windows PowerShell 5 veya üzeri bulundu: %PSExec%
echo.
echo ⏳ Yönetici izni isteniyor. Lütfen "Evet"e tıklayın...
echo.

:: ExecutionPolicy yalnızca bu PowerShell işlemi için Bypass olur; ayar kalıcı olarak değiştirilmez.
:: Script klasörünü çalışma dizini yaparak yolların boşluk içermesi sorununu önle.
set "OPTEMIZ_SCRIPT_DIR=%ScriptDir%"
"%PSExec%" -NoProfile -ExecutionPolicy Bypass -Command "Start-Process -FilePath '%PSExec%' -ArgumentList '-NoProfile -ExecutionPolicy Bypass -File Optemiz.ps1' -WorkingDirectory $env:OPTEMIZ_SCRIPT_DIR -Verb RunAs -Wait"
if errorlevel 1 (
    echo.
    echo ⚠️ Başlatma sırasında bir hata oluştu veya yönetici izni reddedildi.
    echo.
    pause
    exit /b 1
)

echo.
echo ✅ Optemiz v2.1.4 kapatıldı. İyi günler dileriz 👑
echo.
pause
endlocal
exit /b 0
