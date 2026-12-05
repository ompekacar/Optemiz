# =============================================
# PerformanceTweaks.ps1 - Performans Optimizasyonu
# =============================================

Write-Log "Performans Optimizasyonu modülü başladı" "INFO" "PerformanceTweaks"

function Show-PerfMenu {
    Clear-Host
    Write-Host "`n╔════════════════════════════════════════════════════════════╗" -ForegroundColor Green
    Write-Host "║              ⚡ PERFORMANS OPTİMİZASYONU v2.1                ║" -ForegroundColor Green
    Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Green
    Write-Host ""

    Write-Host "   1. Yüksek Performans Güç Planı" -ForegroundColor Cyan
    Write-Host "   2. Görsel Efektleri Azalt" -ForegroundColor Cyan
    Write-Host "   3. Hizmetleri İncele / İsteğe Bağlı Optimize Et" -ForegroundColor Cyan
    Write-Host "   4. Başlangıç Programlarını Göster" -ForegroundColor Cyan
    Write-Host "   5. ⚡ Full Performance Optimization (Onaylı)" -ForegroundColor Magenta
    Write-Host "   0. Ana Menüye Dön" -ForegroundColor Red
    Write-Host "`n════════════════════════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host "   Seçiminiz → " -ForegroundColor Yellow -NoNewline
}

do {
    Show-PerfMenu
    $perfChoice = Read-Host

    switch ($perfChoice) {
        "1" {
            Write-Host "`n⚡ Yüksek Performans planı aktif ediliyor..." -ForegroundColor Yellow
            Write-Log "Yüksek Performans planı aktif ediliyor" "INFO" "PerformanceTweaks"
            try {
                Set-OptemizPowerPlan -Scheme "8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c"
                Write-Log "Yüksek Performans planı aktif edildi" "SUCCESS" "PerformanceTweaks"
                Write-Host "✅ Yüksek Performans planı aktif edildi." -ForegroundColor Green
            } catch {
                Write-Log "Performans planı hatası: $($_.Exception.Message)" "ERROR" "PerformanceTweaks"
                Write-Host "❌ Hata oluştu: $($_.Exception.Message)" -ForegroundColor Red
            }
        }
        "2" {
            Write-Host "`n🎨 Görsel efektler azaltılıyor..." -ForegroundColor Yellow
            Write-Log "Görsel efektler azaltılıyor" "INFO" "PerformanceTweaks"
            try {
                $visualPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects"
                Set-OptemizRegistryDword -Path $visualPath -Name "VisualFXSetting" -Value 2
                Write-Log "Görsel efektler performans için azaltıldı" "SUCCESS" "PerformanceTweaks"
                Write-Host "✅ Görsel efektler performans için azaltıldı." -ForegroundColor Green
            } catch {
                Write-Log "Görsel efektler hatası: $($_.Exception.Message)" "WARNING" "PerformanceTweaks"
                Write-Host "⚠️  Görsel efektler değiştirilemedi." -ForegroundColor Yellow
            }
        }
        "3" {
            Write-Host "`n⚠️ Hizmetleri elle değiştirmek Windows Search, SysMain ve tanılama özelliklerini etkileyebilir." -ForegroundColor Yellow
            Write-Host "Değişiklikler yedeklenir; ana menüdeki geri alma seçeneği kullanılabilir." -ForegroundColor Yellow
            $confirm = Read-Host "Seçili hizmetleri Manual yapmak istiyor musunuz? (E/H)"
            if ($confirm -match '^[Ee]$') {
                $Services = @("SysMain", "WSearch", "DiagTrack", "dps", "XblAuthManager", "XblGameSave")
                $optimizedCount = 0
                $availableCount = 0
                $serviceErrors = New-Object 'System.Collections.Generic.List[string]'
                foreach ($svc in $Services) {
                    if (Get-Service -Name $svc -ErrorAction SilentlyContinue) {
                        $availableCount++
                        try {
                            Set-OptemizServiceStartup -Name $svc -StartupType Manual
                            $optimizedCount++
                        } catch {
                            $serviceErrors.Add("$svc | $($_.Exception.Message)")
                        }
                    }
                }
                if ($serviceErrors.Count -gt 0) {
                    Write-Log "Hizmet ayarları kısmen uygulandı ($optimizedCount); başarısız: $($serviceErrors.Count)" "WARNING" "PerformanceTweaks" ($serviceErrors -join [Environment]::NewLine)
                } elseif ($availableCount -eq 0) {
                    Write-Log "Bu Windows kurulumunda listelenen hizmetler bulunamadı" "INFO" "PerformanceTweaks"
                } else {
                    Write-Log "Onaylanan hizmet ayarları uygulandı ($optimizedCount hizmet)" "SUCCESS" "PerformanceTweaks"
                }
            } else {
                Write-Log "Hizmet ayarı değişikliği iptal edildi" "INFO" "PerformanceTweaks"
            }
        }
        "4" {
            Write-Host "`n🚀 Başlangıç Programları:" -ForegroundColor Cyan
            try {
                Write-Log "Başlangıç programları sorgulanıyor" "INFO" "PerformanceTweaks"
                $startupApps = Get-CimInstance Win32_StartupCommand -ErrorAction Stop
                if ($startupApps) {
                    $startupApps | Select-Object Name, Command | Format-Table -AutoSize
                    Write-Log "Başlangıç programları görüntülendi" "SUCCESS" "PerformanceTweaks"
                } else {
                    Write-Host "   Başlangıç programı bulunamadı." -ForegroundColor Yellow
                }
            } catch {
                Write-Log "Başlangıç programları sorgusu hatası: $($_.Exception.Message)" "WARNING" "PerformanceTweaks"
                Write-Host "⚠️  Başlangıç programları alınamadı." -ForegroundColor Yellow
            }
        }
        "5" {
            Write-Host "`n⚠️ Güç planı, görsel efektler ve hizmet ayarları değiştirilecek." -ForegroundColor Yellow
            Write-Host "Hizmet değişiklikleri Search/SysMain özelliklerini etkileyebilir; ayarlar geri alınabilir." -ForegroundColor Yellow
            $confirm = Read-Host "Tam performans ayarlarını uygulamak istiyor musunuz? (E/H)"
            if ($confirm -match '^[Ee]$') {
                Write-Host "`n🚀 FULL PERFORMANS OPTİMİZASYONU BAŞLIYOR..." -ForegroundColor Magenta
                Write-Log "Full performans optimizasyonu başlatılıyor" "INFO" "PerformanceTweaks"
                try {
                    Write-Host "   → Yüksek performans planı aktif ediliyor..." -ForegroundColor Yellow
                    Set-OptemizPowerPlan -Scheme "8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c"

                    Write-Host "   → Görsel efektler azaltılıyor..." -ForegroundColor Yellow
                    $visualPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects"
                    Set-OptemizRegistryDword -Path $visualPath -Name "VisualFXSetting" -Value 2

                    Write-Host "   → Arka plan hizmetleri optimize ediliyor..." -ForegroundColor Yellow
                    $Services = @("SysMain", "WSearch")
                    $serviceErrors = New-Object 'System.Collections.Generic.List[string]'
                    foreach ($svc in $Services) {
                        if (Get-Service -Name $svc -ErrorAction SilentlyContinue) {
                            try { Set-OptemizServiceStartup -Name $svc -StartupType Manual }
                            catch { $serviceErrors.Add("$svc | $($_.Exception.Message)") }
                        }
                    }

                    if ($serviceErrors.Count -gt 0) {
                        Write-Log "Performans ayarları kısmen uygulandı; hizmet hatası: $($serviceErrors.Count)" "WARNING" "PerformanceTweaks" ($serviceErrors -join [Environment]::NewLine)
                    } else {
                        Write-Log "Full Performans Optimizasyonu tamamlandı" "SUCCESS" "PerformanceTweaks"
                        Write-Host "✅ Tam performans optimizasyonu tamamlandı!" -ForegroundColor Green
                    }
                } catch {
                    Write-Log "Full performans ayarları kısmen uygulanmış olabilir: $($_.Exception.Message)" "ERROR" "PerformanceTweaks"
                    Write-Host "❌ Hata oluştu. Ana menüden ayarları geri alabilirsiniz." -ForegroundColor Red
                }
            } else {
                Write-Log "Tam performans optimizasyonu kullanıcı tarafından iptal edildi" "INFO" "PerformanceTweaks"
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
    if ($perfChoice -ne "0") { 
        Read-Host "`nDevam etmek için Enter tuşuna basın..." 
    }
} while ($perfChoice -ne "0")
Clear-Host

Write-Log "PerformanceTweaks modülü kapatıldı" "SUCCESS" "PerformanceTweaks"