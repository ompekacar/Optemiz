# =============================================
# SystemScan.ps1 - Sistem Taraması ve Onarım
# =============================================

Write-Log "Sistem Taraması ve Onarım modülü başladı" "INFO" "SystemScan"

function Show-SystemMenu {
    Clear-Host
    Write-Host "`n╔═══════════════════════════════════════════════════════════╗" -ForegroundColor Green
    Write-Host "║              🛠️  SİSTEM TARAMASI                           ║" -ForegroundColor Green
    Write-Host "╚═══════════════════════════════════════════════════════════╝" -ForegroundColor Green
    Write-Host ""
    Write-Host "   1. Sistem Dosyalarını Tara (SFC)" -ForegroundColor Cyan
    Write-Host "   2. DISM Onarımı" -ForegroundColor Cyan
    Write-Host "   3. SFC + DISM Tam Onarım" -ForegroundColor Magenta
    Write-Host "   4. Sistem Sağlığı Raporu" -ForegroundColor Cyan
    Write-Host "   5. Windows Güncellemelerini Kontrol Et" -ForegroundColor Cyan
    Write-Host "   0. Ana Menüye Dön" -ForegroundColor Red
}

do {
    Show-SystemMenu
    $sysChoice = Read-Host "Seçiminiz"

    switch ($sysChoice) {
        "1" {
            try {
                $result = Invoke-NativeCommand -AllowNonZero -FilePath "sfc.exe" -Arguments @("/scannow")
                if ($result.ExitCode -eq 0) {
                    Write-Log "SFC taraması tamamlandı" "SUCCESS" "SystemScan" $result.Output
                } else {
                    Write-Log "SFC taraması sorunla tamamlandı" "WARNING" "SystemScan" "Kod: $($result.ExitCode)"
                }
            } catch { Write-Log "SFC taraması hatası: $($_.Exception.Message)" "ERROR" "SystemScan" }
        }
        "2" {
            try {
                $result = Invoke-NativeCommand -AllowNonZero -FilePath "DISM.exe" -Arguments @("/Online", "/Cleanup-Image", "/RestoreHealth")
                if ($result.ExitCode -eq 0) {
                    Write-Log "DISM onarımı tamamlandı" "SUCCESS" "SystemScan" $result.Output
                } else {
                    Write-Log "DISM onarımı sorunla tamamlandı" "WARNING" "SystemScan" "Kod: $($result.ExitCode)"
                }
            } catch { Write-Log "DISM onarımı hatası: $($_.Exception.Message)" "ERROR" "SystemScan" }
        }
        "3" {
            try {
                Backup-Registry -ModuleName "SystemRepair" | Out-Null
                $sfc = Invoke-NativeCommand -AllowNonZero -FilePath "sfc.exe" -Arguments @("/scannow")
                if ($sfc.ExitCode -ne 0) { Write-Log "SFC kodu: $($sfc.ExitCode)" "WARNING" "SystemScan" }

                $dism = Invoke-NativeCommand -AllowNonZero -FilePath "DISM.exe" -Arguments @("/Online", "/Cleanup-Image", "/RestoreHealth")
                if ($dism.ExitCode -eq 0) {
                    Write-Log "Tam sistem onarımı tamamlandı" "SUCCESS" "SystemScan"
                } else {
                    Write-Log "DISM onarımı sorunla tamamlandı" "WARNING" "SystemScan" "Kod: $($dism.ExitCode)"
                }
            } catch { Write-Log "Tam sistem onarımı hatası: $($_.Exception.Message)" "ERROR" "SystemScan" }
        }
        "4" {
            try {
                $compInfo = Get-ComputerInfo -ErrorAction Stop
                Write-Host "İşletim Sistemi: $($compInfo.WindowsProductName)" -ForegroundColor Cyan
                Write-Host "Sürüm: $($compInfo.WindowsVersion) Derleme: $($compInfo.OsBuildNumber)" -ForegroundColor White
                Write-Host "Mimari: $($compInfo.OsArchitecture)" -ForegroundColor White
                Write-Log "Sistem sağlığı raporu görüntülendi" "SUCCESS" "SystemScan"
            } catch { Write-Log "Sistem raporu hatası: $($_.Exception.Message)" "WARNING" "SystemScan" }
        }
        "5" {
            try {
                $result = Invoke-NativeCommand -AllowNonZero -FilePath "usoclient.exe" -Arguments @("StartScan")
                if ($result.ExitCode -eq 0) {
                    Write-Log "Windows Update taraması başlatıldı" "SUCCESS" "SystemScan"
                } else {
                    Write-Log "Windows Update taraması başlatılamadı" "WARNING" "SystemScan" "Kod: $($result.ExitCode)"
                }
            } catch { Write-Log "Windows Update hatası: $($_.Exception.Message)" "WARNING" "SystemScan" }
        }
        "0" { break }
        default { Write-Host "❌ Geçersiz seçim!" -ForegroundColor Red }
    }

    if ($sysChoice -ne "0") { Read-Host "`nDevam etmek için Enter tuşuna basın..." }
} while ($sysChoice -ne "0")

Clear-Host
Write-Log "SystemScan modülü kapatıldı" "SUCCESS" "SystemScan"
