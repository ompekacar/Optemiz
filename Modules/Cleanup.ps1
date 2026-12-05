# =============================================
# Cleanup.ps1 - Temizlik ve Optimizasyon
# =============================================

Write-Log "Temizlik ve Optimizasyon modülü başladı" "INFO" "Cleanup"

function Show-CleanupMenu {
    Clear-Host
    Write-Host "`n╔═══════════════════════════════════════════════════════════╗" -ForegroundColor Green
    Write-Host "║              🧹 TEMİZLİK VE OPTİMİZASYON                  ║" -ForegroundColor Green
    Write-Host "╚═══════════════════════════════════════════════════════════╝" -ForegroundColor Green
    Write-Host ""
    Write-Host "   1. Windows Disk Temizleme Aracı" -ForegroundColor Cyan
    Write-Host "   2. Geçici Dosyaları Temizle" -ForegroundColor Cyan
    Write-Host "   3. Önbellek ve Güncelleme Dosyalarını Temizle" -ForegroundColor Cyan
    Write-Host "   4. ⚡ Tam Temizlik" -ForegroundColor Magenta
    Write-Host "   0. Ana Menüye Dön" -ForegroundColor Red
}

do {
    Show-CleanupMenu
    $cleanChoice = Read-Host "Seçiminiz"

    switch ($cleanChoice) {
        "1" {
            Write-Host "`n🧼 Windows Disk Temizleme aracı kontrol ediliyor..." -ForegroundColor Yellow
            try {
                $cleanMgr = Get-Command cleanmgr.exe -ErrorAction Stop
                $result = Invoke-NativeCommand -AllowNonZero -FilePath $cleanMgr.Source -Arguments @("/sagerun:1")
                if ($result.ExitCode -eq 0) {
                    Write-Log "Disk Temizleme aracı başarıyla çalıştırıldı" "SUCCESS" "Cleanup"
                } else {
                    Write-Log "Disk Temizleme ayarı bulunamadı veya /sagerun:1 çalıştırılamadı" "WARNING" "Cleanup" "Çıkış kodu: $($result.ExitCode)"
                }
            } catch {
                Write-Log "Disk Temizleme hatası: $($_.Exception.Message)" "WARNING" "Cleanup"
            }
        }
        "2" {
            Write-Host "`n🗑️  Geçici dosyalar temizleniyor..." -ForegroundColor Yellow
            $skipped = 0
            foreach ($folder in @($env:TEMP, "C:\Windows\Temp", "C:\Windows\Prefetch")) {
                if (-not (Test-Path -LiteralPath $folder)) { continue }
                foreach ($item in Get-ChildItem -LiteralPath $folder -Force -ErrorAction SilentlyContinue) {
                    try { Remove-Item -LiteralPath $item.FullName -Recurse -Force -ErrorAction Stop }
                    catch { $skipped++ }
                }
            }
            Write-Log "Geçici dosyalar temizlendi; atlanan öğe: $skipped" "SUCCESS" "Cleanup"
        }
        "3" {
            Write-Host "`n🔄 Önbellek ve güncelleme dosyaları temizleniyor..." -ForegroundColor Yellow
            $failed = 0
            foreach ($folder in @("C:\Windows\Prefetch", "C:\Windows\SoftwareDistribution\Download", "$env:LOCALAPPDATA\Microsoft\Windows\INetCache")) {
                if (-not (Test-Path -LiteralPath $folder)) { continue }
                foreach ($item in Get-ChildItem -LiteralPath $folder -Force -ErrorAction SilentlyContinue) {
                    try { Remove-Item -LiteralPath $item.FullName -Recurse -Force -ErrorAction Stop }
                    catch { $failed++ }
                }
            }
            Write-Log "Önbellek temizliği tamamlandı; atlanan öğe: $failed" "SUCCESS" "Cleanup"
        }
        "4" {
            Write-Host "`n🚀 TAM TEMİZLİK MODU BAŞLIYOR..." -ForegroundColor Magenta
            try {
                Backup-Registry -ModuleName "Cleanup" | Out-Null
                foreach ($folder in @($env:TEMP, "C:\Windows\Temp", "C:\Windows\Prefetch", "C:\Windows\SoftwareDistribution\Download")) {
                    if (-not (Test-Path -LiteralPath $folder)) { continue }
                    foreach ($item in Get-ChildItem -LiteralPath $folder -Force -ErrorAction SilentlyContinue) {
                        try { Remove-Item -LiteralPath $item.FullName -Recurse -Force -ErrorAction Stop } catch { }
                    }
                }
                Write-Log "Tam temizlik paketi uygulandı" "SUCCESS" "Cleanup"
            } catch {
                Write-Log "Tam temizlik hatası: $($_.Exception.Message)" "WARNING" "Cleanup"
            }
        }
        "0" { break }
        default { Write-Host "❌ Geçersiz seçim!" -ForegroundColor Red }
    }

    if ($cleanChoice -ne "0") { Read-Host "`nDevam etmek için Enter tuşuna basın..." }
} while ($cleanChoice -ne "0")

Clear-Host
Write-Log "Cleanup modülü kapatıldı" "SUCCESS" "Cleanup"
