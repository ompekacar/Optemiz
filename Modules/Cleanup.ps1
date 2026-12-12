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
    Write-Host "   2. Güvenli Geçici Dosya Temizliği" -ForegroundColor Cyan
    Write-Host "   3. Kullanıcı İnternet Önbelleğini Temizle" -ForegroundColor Cyan
    Write-Host "   4. ⚡ Güvenli Tam Temizlik" -ForegroundColor Magenta
    Write-Host "   0. Ana Menüye Dön" -ForegroundColor Red
}

do {
    Show-CleanupMenu
    $cleanChoice = Read-Host "Seçiminiz"

    switch ($cleanChoice) {
        "1" {
            Write-Host "`n🧼 Windows Disk Temizleme aracı açılıyor..." -ForegroundColor Yellow
            try {
                $cleanMgr = Get-Command cleanmgr.exe -ErrorAction Stop
                Start-Process -FilePath $cleanMgr.Source -ErrorAction Stop
                Write-Log "Windows Disk Temizleme aracı açıldı; temizlenecek öğeleri Windows'ta seçin" "INFO" "Cleanup"
            } catch {
                Write-Log "Disk Temizleme aracı açılamadı: $($_.Exception.Message)" "WARNING" "Cleanup"
            }
        }
        "2" {
            Write-Host "`n🗑️  Yalnızca doğrulanmış geçici klasörlerin içeriği temizlenecek." -ForegroundColor Yellow
            $confirm = Read-Host "Devam etmek istiyor musunuz? (E/H)"
            if ($confirm -match '^[Ee]$') {
                $result = Invoke-OptemizTempCleanup
                if ($result.InUseCount -gt 0) {
                    Write-Log "Kullanımda olan geçici öğe güvenlik için atlandı: $($result.InUseCount)" "INFO" "Cleanup" ($result.InUseItems -join [Environment]::NewLine)
                }
                if ($result.OtherSkippedCount -gt 0) {
                    Write-Log "Temizlikte güvenlik veya erişim nedeniyle atlanan öğe: $($result.OtherSkippedCount)" "WARNING" "Cleanup" ($result.OtherSkippedItems -join [Environment]::NewLine)
                } elseif ($result.InUseCount -eq 0) {
                    Write-Log "Geçici dosya temizliği tamamlandı; kaldırılan öğe: $($result.RemovedCount)" "SUCCESS" "Cleanup"
                }
            } else {
                Write-Log "Geçici dosya temizliği kullanıcı tarafından iptal edildi" "INFO" "Cleanup"
            }
        }
        "3" {
            Write-Host "`n🌐 Kullanıcı internet önbelleği temizlenecek; bazı siteler sonraki açılışta yeniden yüklenebilir." -ForegroundColor Yellow
            $confirm = Read-Host "Devam etmek istiyor musunuz? (E/H)"
            if ($confirm -match '^[Ee]$') {
                $cacheFolder = if ($env:LOCALAPPDATA) { Join-Path $env:LOCALAPPDATA "Microsoft\Windows\INetCache" } else { $null }
                $skippedItems = New-Object 'System.Collections.Generic.List[string]'
                $removed = 0
                if (-not $cacheFolder -or -not (Test-Path -LiteralPath $cacheFolder -PathType Container)) {
                    Write-Log "Kullanıcı internet önbelleği klasörü bulunamadı" "INFO" "Cleanup"
                } else {
                    try {
                        foreach ($item in Get-ChildItem -LiteralPath $cacheFolder -Force -ErrorAction Stop) {
                            if ($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) {
                                $skippedItems.Add("$($item.FullName) | Bağlantı/junction olduğu için atlandı")
                                continue
                            }
                            try {
                                Remove-Item -LiteralPath $item.FullName -Recurse -Force -ErrorAction Stop
                                $removed++
                            } catch {
                                $skippedItems.Add("$($item.FullName) | $($_.Exception.Message)")
                            }
                        }
                    } catch {
                        $skippedItems.Add("$cacheFolder | $($_.Exception.Message)")
                    }
                    if ($skippedItems.Count -gt 0) {
                        Write-Log "Kullanıcı internet önbelleği temizlendi; kaldırılan öğe: $removed, atlanan: $($skippedItems.Count)" "WARNING" "Cleanup" ($skippedItems -join [Environment]::NewLine)
                    } else {
                        Write-Log "Kullanıcı internet önbelleği temizlendi; kaldırılan öğe: $removed" "SUCCESS" "Cleanup"
                    }
                }
            } else {
                Write-Log "Önbellek temizliği kullanıcı tarafından iptal edildi" "INFO" "Cleanup"
            }
        }
        "4" {
            Write-Host "`n🚀 Güvenli tam temizlik yalnızca doğrulanmış geçici klasörleri kapsar." -ForegroundColor Magenta
            $confirm = Read-Host "Devam etmek istiyor musunuz? (E/H)"
            if ($confirm -match '^[Ee]$') {
                $result = Invoke-OptemizTempCleanup
                if ($result.InUseCount -gt 0) {
                    Write-Log "Kullanımda olan geçici öğe güvenlik için atlandı: $($result.InUseCount)" "INFO" "Cleanup" ($result.InUseItems -join [Environment]::NewLine)
                }
                if ($result.OtherSkippedCount -gt 0) {
                    Write-Log "Temizlikte güvenlik veya erişim nedeniyle atlanan öğe: $($result.OtherSkippedCount)" "WARNING" "Cleanup" ($result.OtherSkippedItems -join [Environment]::NewLine)
                } elseif ($result.InUseCount -eq 0) {
                    Write-Log "Güvenli tam temizlik tamamlandı; kaldırılan öğe: $($result.RemovedCount)" "SUCCESS" "Cleanup"
                }
            } else {
                Write-Log "Tam temizlik kullanıcı tarafından iptal edildi" "INFO" "Cleanup"
            }
        }
        "0" { break }
        default { Write-Host "❌ Geçersiz seçim!" -ForegroundColor Red }
    }

    if ($cleanChoice -ne "0") { Read-Host "`nDevam etmek için Enter tuşuna basın..." }
} while ($cleanChoice -ne "0")

Clear-Host
Write-Log "Cleanup modülü kapatıldı" "SUCCESS" "Cleanup"
