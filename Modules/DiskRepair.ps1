# =============================================
# DiskRepair.ps1 - Disk Kontrol ve Onarım
# =============================================

Write-Log "Disk Kontrol ve Onarım modülü başladı" "INFO" "DiskRepair"

function Show-DiskMenu {
    Clear-Host
    Write-Host "`n╔════════════════════════════════════════════════════════════╗" -ForegroundColor Green
    Write-Host "║              💾 DİSK KONTROL VE ONARIM v2.1                  ║" -ForegroundColor Green
    Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Green
    Write-Host ""

    Write-Host "   1. Tüm Diskleri ve Durumlarını Göster" -ForegroundColor Cyan
    Write-Host "   2. Windows Sistem Sürücüsünü CHKDSK ile Onar" -ForegroundColor Cyan
    Write-Host "   3. Tüm Sürücüleri Tara" -ForegroundColor Cyan
    Write-Host "   4. Disk Temizleme Aracı" -ForegroundColor Cyan
    Write-Host "   5. SFC + DISM Onarımı" -ForegroundColor Cyan
    Write-Host "   0. Ana Menüye Dön" -ForegroundColor Red
    Write-Host "`n════════════════════════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host "   Seçiminiz → " -ForegroundColor Yellow -NoNewline
}

do {
    Show-DiskMenu
    $diskChoice = Read-Host

    switch ($diskChoice) {
        "1" {
            Write-Host "`n💾 Diskler listeleniyor..." -ForegroundColor Yellow
            Write-Log "Disk durumu sorgulanıyor" "INFO" "DiskRepair"
            try {
                $disks = Get-PhysicalDisk -ErrorAction Stop
                if ($disks) {
                    $disks | Select-Object FriendlyName, MediaType, HealthStatus, Size, OperationalStatus | 
                        Format-Table -AutoSize
                    Write-Log "Disk bilgileri başarıyla görüntülendi" "SUCCESS" "DiskRepair"
                } else {
                    Write-Host "⚠️  Disk bilgileri alınamadı." -ForegroundColor Yellow
                }
            } catch {
                Write-Log "Disk sorgusu hatası: $($_.Exception.Message)" "WARNING" "DiskRepair"
                Write-Host "⚠️  Disk bilgileri alınamadı: $($_.Exception.Message)" -ForegroundColor Yellow
            }
        }
        "2" {
            $systemDrive = $env:SystemDrive
            Write-Host "`n⚠️  $systemDrive sürücüsü CHKDSK /f /r ile onarılacak (yeniden başlatma gerekebilir)." -ForegroundColor Yellow
            $confirm = Read-Host "Devam etmek istiyor musunuz? (E/H)"
            if ($confirm -match '^[Ee]$') {
                try {
                    if ($systemDrive -notmatch '^[A-Za-z]:$') { throw "Windows sistem sürücüsü belirlenemedi." }
                    Write-Host "`n🔍 Tarama başlıyor..." -ForegroundColor Yellow
                    & chkdsk.exe $systemDrive /f /r
                    $exitCode = $LASTEXITCODE
                    if ($exitCode -eq 0) {
                        Write-Log "CHKDSK işlemi tamamlandı; çıkış kodu: 0" "SUCCESS" "DiskRepair"
                        Write-Host "✅ CHKDSK tamamlandı; ayrıntı konsolda görüntülendi." -ForegroundColor Green
                    } else {
                        Write-Log "CHKDSK başarısız; çıkış kodu: $exitCode" "WARNING" "DiskRepair"
                        Write-Host "⚠️  CHKDSK uyarı veya hatayla tamamlandı." -ForegroundColor Yellow
                    }
                } catch {
                    Write-Log "CHKDSK hatası: $($_.Exception.Message)" "ERROR" "DiskRepair"
                    Write-Host "❌ Hata: $($_.Exception.Message)" -ForegroundColor Red
                }
            } else {
                Write-Log "CHKDSK kullanıcı tarafından iptal edildi" "INFO" "DiskRepair"
                Write-Host "⏭️  İptal edildi." -ForegroundColor Cyan
            }
        }
        "3" {
            Write-Host "`n🔄 Tüm sürücüler taranıyor..." -ForegroundColor Yellow
            Write-Log "Tüm disk taraması başlatılıyor" "INFO" "DiskRepair"
            try {
                $allVolumes = @(Get-Volume -ErrorAction Stop | Where-Object DriveLetter)
                $volumes = @($allVolumes | Where-Object FileSystem -eq "NTFS")
                $scanCount = 0
                $failedScans = New-Object 'System.Collections.Generic.List[string]'
                foreach ($volume in @($allVolumes | Where-Object { $_.FileSystem -ne "NTFS" })) {
                    $failedScans.Add("$($volume.DriveLetter): | $($volume.FileSystem) dosya sistemi için NTFS çevrimiçi taraması atlandı")
                }
                
                foreach ($vol in $volumes) {
                    Write-Host "   → Taranıyor: $($vol.DriveLetter):" -ForegroundColor Yellow
                    $result = Invoke-NativeCommand -AllowNonZero -FilePath "chkdsk.exe" -Arguments @("$($vol.DriveLetter):", "/scan")
                    if ($result.ExitCode -eq 0) {
                        $scanCount++
                    } else {
                        $failedScans.Add("$($vol.DriveLetter): | Kod: $($result.ExitCode)`n$($result.Output)")
                    }
                }

                if ($volumes.Count -eq 0 -and $failedScans.Count -eq 0) {
                    Write-Log "Taranacak sürücü bulunamadı" "INFO" "DiskRepair"
                    Write-Host "Taranacak sürücü bulunamadı." -ForegroundColor Yellow
                } elseif ($failedScans.Count -gt 0) {
                    Write-Log "Sürücü taramaları kısmen tamamlandı; başarılı: $scanCount, başarısız: $($failedScans.Count)" "WARNING" "DiskRepair" ($failedScans -join [Environment]::NewLine)
                    Write-Host "⚠️  Bazı sürücüler taranamadı; raporu inceleyin." -ForegroundColor Yellow
                } else {
                    Write-Log "Tüm sürücüler tarandı ($scanCount sürücü)" "SUCCESS" "DiskRepair"
                    Write-Host "✅ Tüm sürücü taraması tamamlandı ($scanCount sürücü)." -ForegroundColor Green
                }
            } catch {
                Write-Log "Disk taraması hatası: $($_.Exception.Message)" "ERROR" "DiskRepair"
                Write-Host "❌ Hata oluştu: $($_.Exception.Message)" -ForegroundColor Red
            }
        }
        "4" {
            Write-Host "`n🧼 Disk Temizleme aracı açılıyor..." -ForegroundColor Yellow
            Write-Log "Disk Temizleme aracı açılıyor" "INFO" "DiskRepair"
            try {
                $cleanMgr = Get-Command cleanmgr.exe -ErrorAction Stop
                Start-Process -FilePath $cleanMgr.Source -ErrorAction Stop
                Write-Log "Disk Temizleme aracı açıldı; temizlenecek öğeleri Windows'ta seçin" "INFO" "DiskRepair"
            } catch {
                Write-Log "Disk Temizleme hatası: $($_.Exception.Message)" "WARNING" "DiskRepair"
                Write-Host "⚠️  Disk Temizleme aracı açılamadı." -ForegroundColor Yellow
            }
        }
        "5" {
            Write-Host "`n🔧 SFC + DISM onarımı başlatılıyor (uzun sürebilir)..." -ForegroundColor Yellow
            Write-Log "SFC + DISM onarımı başlatılıyor" "INFO" "DiskRepair"
            try {
                Write-Host "   → SFC taraması başlıyor..." -ForegroundColor Yellow
                $sfc = Invoke-NativeCommand -AllowNonZero -FilePath "sfc.exe" -Arguments @("/scannow")
                $sfcOutcome = Get-OptemizSfcOutcome -ExitCode $sfc.ExitCode -Output $sfc.Output
                Write-Log $sfcOutcome.Message $sfcOutcome.Level "DiskRepair" $sfc.Output
                
                Write-Host "   → DISM onarımı başlıyor..." -ForegroundColor Yellow
                $dism = Invoke-NativeCommand -AllowNonZero -FilePath "DISM.exe" -Arguments @("/Online", "/Cleanup-Image", "/RestoreHealth")
                if ($dism.ExitCode -eq 0) {
                    Write-Log "DISM onarımı başarıyla tamamlandı" "SUCCESS" "DiskRepair" $dism.Output
                } else {
                    Write-Log "DISM onarımı başarısız; çıkış kodu: $($dism.ExitCode)" "WARNING" "DiskRepair" $dism.Output
                }
                
                if ($sfc.ExitCode -eq 0 -and $dism.ExitCode -eq 0 -and $sfcOutcome.Level -eq "SUCCESS") {
                    Write-Host "✅ SFC + DISM tamamlandı; SFC sonucunu raporda inceleyin." -ForegroundColor Green
                } else {
                    Write-Host "⚠️  SFC veya DISM uyarı/hata verdi; raporu inceleyin." -ForegroundColor Yellow
                }
            } catch {
                Write-Log "SFC + DISM onarımı hatası: $($_.Exception.Message)" "ERROR" "DiskRepair"
                Write-Host "❌ Hata oluştu: $($_.Exception.Message)" -ForegroundColor Red
            }
        }
        "0" { 
            Write-Host "`nAna menüye dönülüyor..." -ForegroundColor Cyan
            break 
        }
        default { 
            Write-Host "❌ Geçersiz seçim! Lütfen 0-5 arasında seçim yapın." -ForegroundColor Red 
        }
    }
    if ($diskChoice -ne "0") { 
        Read-Host "`nDevam etmek için Enter tuşuna basın..." 
    }
} while ($diskChoice -ne "0")
Clear-Host

Write-Log "DiskRepair modülü kapatıldı" "SUCCESS" "DiskRepair"