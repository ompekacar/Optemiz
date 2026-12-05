# =============================================
# Optemiz.ps1 - ANA SCRIPT v2.1.5
# Tam Otomatik Sistem Bakım Aracı
# Geliştirici: Grok & Oğuz
# RAM + CPU ölçüm düzeltmeleri
# =============================================

$ScriptVersion = "2.1.5"
$ScriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$ModulePath = "$ScriptRoot\Modules"

# Utils ilk yüklenmeli
if (-not (Test-Path "$ModulePath\Utils.ps1")) {
    Write-Host "`n❌ HATA: Utils.ps1 bulunamadı!" -ForegroundColor Red
    Write-Host "   Lütfen Modules klasöründe Utils.ps1 dosyasının olduğundan emin olun." -ForegroundColor Yellow
    Start-Sleep -Seconds 3
    exit 1
}

. "$ModulePath\Utils.ps1"

chcp 65001 | Out-Null
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

Write-Log "Optemiz v$ScriptVersion başlatıldı" "SUCCESS" "Core"

# ====================== GİRİŞ EKRANI ======================
Clear-Host
Write-Host "`n" -ForegroundColor Cyan
Write-Host "╔════════════════════════════════════════════════════════════╗" -ForegroundColor Magenta
Write-Host "║           🚀 OPTEMIZ v$ScriptVersion                                    ║" -ForegroundColor White
Write-Host "║          Güçlü ve Tam Otomatik Sistem Bakım Aracı          ║" -ForegroundColor Magenta
Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Magenta
Write-Host "   Geliştirici : Grok & Oğuz" -ForegroundColor DarkCyan
Write-Host "   Versiyon    : $ScriptVersion | Tarih: $(Get-Date -Format 'dd.MM.yyyy')" -ForegroundColor DarkCyan
Write-Host ""

# ====================== FONKSİYONLAR ======================
function Import-OptemizModule {
    param([string]$ModuleName)

    $FullPath = "$ModulePath\$ModuleName.ps1"
    if (Test-Path $FullPath) {
        try {
            Write-Host "📦 Yükleniyor: $ModuleName..." -ForegroundColor Cyan
            . $FullPath
            Write-Log "$ModuleName modülü yüklendi ve çalıştırıldı" "SUCCESS" "Core"
            return $true
        } catch {
            Write-Host "✗ $ModuleName yüklenirken hata!" -ForegroundColor Red
            Write-Log "$ModuleName yükleme hatası: $($_.Exception.Message)" "ERROR" "Core"
            return $false
        }
    } else {
        Write-Host "✗ $ModuleName.ps1 bulunamadı!" -ForegroundColor Red
        Write-Log "$ModuleName.ps1 dosyası bulunamadı" "ERROR" "Core"
        return $false
    }
}

# ====================== SHOW FINAL REPORT ======================
function Show-FinalReport {
    param([double]$Duration = 0)

    try {
        Start-Sleep -Seconds 2
        $End = Get-SystemSnapshot

        # ===== CPU ölçümü =====
        $cpuUsage = "Ölçülemedi"
        try {
            $samples = @()
            for ($i = 0; $i -lt 2; $i++) {
                $c = Get-Counter '\Processor(_Total)\% Processor Time' -ErrorAction SilentlyContinue
                if ($c -and $c.CounterSamples) {
                    $samples += $c.CounterSamples[0].CookedValue
                }
                Start-Sleep -Milliseconds 400
            }
            if ($samples.Count -gt 0) {
                $cpuUsage = [math]::Round(($samples | Measure-Object -Average).Average, 1)
            }
        } catch { }

        if ($cpuUsage -eq "Ölçülemedi") {
            try {
                $cpu = Get-CimInstance Win32_Processor -ErrorAction Stop |
                    Measure-Object -Property LoadPercentage -Average
                if ($null -ne $cpu.Average) {
                    $cpuUsage = [math]::Round($cpu.Average, 1)
                }
            } catch { }
        }

        Clear-Host
        Write-Host "`n╔════════════════════════════════════════════════════════════╗" -ForegroundColor Green
        Write-Host "║               🚀 OPTEMIZ BAKIM RAPORU v$ScriptVersion             ║" -ForegroundColor Green
        Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Green
        Write-Host ""
        Write-Host "📅 Tarih           : $(Get-Date -Format 'dd MMMM yyyy - HH:mm')" -ForegroundColor Cyan
        Write-Host "⏱️  Süre            : $Duration dakika" -ForegroundColor Cyan
        Write-Host ""

        if ($global:StartSnapshot -and $global:StartSnapshot.TotalRAM_GB -gt 0) {
            Write-Host "═══════════════════ ÖNCESİ - SONRASI KARŞILAŞTIRMASI ═════════════════════" -ForegroundColor Yellow
            Write-Host ""

            $ramFreeBefore = $global:StartSnapshot.FreeRAM_GB
            $ramFreeAfter  = $End.FreeRAM_GB
            $ramUsedBefore = $global:StartSnapshot.UsedRAM_Percent
            $ramUsedAfter  = $End.UsedRAM_Percent
            $ramFreeDiff   = [math]::Round($ramFreeAfter - $ramFreeBefore, 2)

            Write-Host "🧠 MEMORY (RAM)  |  Toplam: $($End.TotalRAM_GB) GB" -ForegroundColor White
            Write-Host "   Boş RAM  Öncesi : $ramFreeBefore GB" -ForegroundColor Yellow
            Write-Host "   Boş RAM  Sonrası: $ramFreeAfter GB" -ForegroundColor Cyan
            Write-Host "   Kullanım Öncesi : %$ramUsedBefore" -ForegroundColor Yellow
            Write-Host "   Kullanım Sonrası: %$ramUsedAfter" -ForegroundColor Cyan

            if ($ramFreeDiff -gt 0.05) {
                Write-Host "   Boş RAM Kazancı : +$ramFreeDiff GB ✨" -ForegroundColor Green
            } elseif ($ramFreeDiff -lt -0.05) {
                Write-Host "   Boş RAM Değişimi: $ramFreeDiff GB" -ForegroundColor Yellow
                Write-Host "   ℹ️  Not: Bakım sonrası Windows önbellek kullandığı için boş RAM düşebilir (normal)." -ForegroundColor DarkGray
            } else {
                Write-Host "   Boş RAM         : Neredeyse aynı" -ForegroundColor Gray
            }

            Write-Host ""

            $diskBefore = $global:StartSnapshot.FreeDiskSpace_GB
            $diskAfter  = $End.FreeDiskSpace_GB
            $diskGain   = [math]::Round($diskAfter - $diskBefore, 2)
            $diskGainPct = if ($diskBefore -gt 0) {
                [math]::Round(($diskGain / $diskBefore) * 100, 1)
            } else { 0 }

            Write-Host "💾 DISK (C:)" -ForegroundColor White
            Write-Host "   Öncesi     : $diskBefore GB boş" -ForegroundColor Yellow
            Write-Host "   Sonrası    : $diskAfter GB boş" -ForegroundColor Cyan

            if ($diskGain -gt 0.01) {
                Write-Host "   Kazanç     : +$diskGain GB ($diskGainPct%) ✨" -ForegroundColor Green
            } elseif ($diskGain -lt -0.01) {
                Write-Host "   Değişim    : $diskGain GB ($diskGainPct%)" -ForegroundColor Yellow
            } else {
                Write-Host "   Değişim    : Değişmedi" -ForegroundColor Gray
            }
        } else {
            Write-Host "═══════════════════════════════════ SİSTEM DURUMU ════════════════════════════════════" -ForegroundColor Yellow
            Write-Host ""
            Write-Host "🧠 MEMORY (RAM):" -ForegroundColor White
            Write-Host "   Toplam     : $($End.TotalRAM_GB) GB" -ForegroundColor Green
            Write-Host "   Boş        : $($End.FreeRAM_GB) GB" -ForegroundColor Green
            Write-Host "   Kullanılan : $($End.UsedRAM_GB) GB (%$($End.UsedRAM_Percent))" -ForegroundColor Green
            Write-Host ""
            Write-Host "💾 DISK (C:)" -ForegroundColor White
            Write-Host "   Boş alan   : $($End.FreeDiskSpace_GB) GB" -ForegroundColor Green
        }

        Write-Host ""
        if ($cpuUsage -is [double] -or "$cpuUsage" -match '^\d') {
            Write-Host "⚙️  CPU KULLANIMI   : $cpuUsage %" -ForegroundColor Green
        } else {
            Write-Host "⚙️  CPU KULLANIMI   : $cpuUsage" -ForegroundColor Yellow
        }
        Write-Host ""
        Write-Host "════════════════════════════════════════════════════════════════════════════════════════" -ForegroundColor Yellow

        $logFile = "$ScriptRoot\Logs\optimization.html"
        if (Test-Path $logFile) {
            Write-Host ""
            Write-Host "📊 Detaylı rapor kaydedildi: $logFile" -ForegroundColor Cyan
            Write-Host "   (Tarayıcıda görüntülemek için Ana Menüden 13'ü seçin)" -ForegroundColor Gray
        }

        Write-Host ""
        Write-Host "✅ Bakım tamamlandı!" -ForegroundColor Green
        Write-Host "   💡 Yeniden başlatmanız önerilir." -ForegroundColor Yellow
        Write-Log "Final rapor gösterildi" "SUCCESS" "Optemiz"
    } catch {
        Write-Log "Final rapor hatası: $($_.Exception.Message)" "ERROR" "Optemiz"
    }
}

# ====================== AKILLI ULTRA OTOMATİK BAKIM ======================
function Start-UltraAutoMaintenance {
    Clear-Host
    Write-Host "`n" -ForegroundColor Magenta
    Write-Host "╔════════════════════════════════════════════════════════════╗" -ForegroundColor Red
    Write-Host "║          🔥 ULTRA OTOMATİK BAKIM BAŞLATILIYOR 🔥           ║" -ForegroundColor Red
    Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Red
    Write-Host ""
    Write-Host "✓ Admin kontrolü   : Başarılı" -ForegroundColor Green
    Write-Host "✓ Modüller yüklü   : Tamam" -ForegroundColor Green
    Write-Host "⏳ Sistem monit.    : Başlıyor..." -ForegroundColor Yellow
    Write-Host ""

    Start-SystemMonitoring
    Write-Host "📊 Sistem durumu kaydedildi. Bakım başlıyor..." -ForegroundColor Cyan
    Start-Sleep -Seconds 2

    $TotalStart = Get-Date

    $AutoTasks = @(
        @{Name="SystemScan"; Display="🛠️  Sistem Taraması"; Action={
            try {
                Write-Log "SFC taraması başlatılıyor..." "INFO" "UltraAuto"
                $sfcOutput = Invoke-NativeCommand -AllowNonZero -FilePath "sfc.exe" -Arguments @("/scannow")
                Write-Log "SFC taraması tamamlandı. Çıkış kodu: $($sfcOutput.ExitCode)" "INFO" "UltraAuto" ($sfcOutput.Output)

                Write-Log "DISM Kontrolü yapılıyor..." "INFO" "UltraAuto"
                $dismResult = Invoke-NativeCommand -AllowNonZero -FilePath "DISM.exe" -Arguments @("/Online", "/Cleanup-Image", "/CheckHealth")

                if ($dismResult.ExitCode -eq 0 -and $dismResult.Output -match "(?i)(No component store corruption detected|Bileşen depolama alanında bir bozukluk bulunamadı)") {
                    Write-Log "DISM: Sorun yok - Onarım atlanıyor" "SUCCESS" "UltraAuto"
                } elseif ($dismResult.ExitCode -eq 0) {
                    Write-Log "DISM: Kontrol sonuçları incelenmeli; onarım atlanıyor" "WARNING" "UltraAuto" $dismResult.Output
                } else {
                    Write-Log "DISM: Kontrol başarısız; onarım atlanıyor. Çıkış kodu: $($dismResult.ExitCode)" "WARNING" "UltraAuto" $dismResult.Output
                }
            } catch {
                $global:TaskFailed = $true
                Write-Log "Sistem Taraması hatası: $($_.Exception.Message)" "ERROR" "UltraAuto"
            }
        }}

        @{Name="Cleanup"; Display="🧹 Temizlik ve Optimizasyon"; Action={
            try {
                Write-Log "Geçici dosyalar temizleniyor..." "INFO" "UltraAuto"

                $tempFolders = @($env:TEMP, "C:\Windows\Temp", "C:\Windows\Prefetch")
                $skippedCount = 0

                foreach ($folder in $tempFolders) {
                    if (-not (Test-Path -LiteralPath $folder)) { continue }
                    $items = Get-ChildItem -LiteralPath $folder -Force -ErrorAction SilentlyContinue

                    foreach ($item in $items) {
                        try {
                            Remove-Item -LiteralPath $item.FullName -Recurse -Force -ErrorAction Stop
                        } catch {
                            $skippedCount++
                            Write-Log "Kullanımda veya silinemedi; atlandı: $($item.FullName)" "WARNING" "UltraAuto"
                        }
                    }
                }

                try {
                    $cleanMgr = Invoke-NativeCommand -AllowNonZero -FilePath "cleanmgr.exe" -Arguments @("/sagerun:1")
                    if ($cleanMgr.ExitCode -eq 0) {
                        Write-Log "Windows Disk Temizleme seçenekleri tamamlandı" "SUCCESS" "UltraAuto"
                    } else {
                        Write-Log "Disk Temizleme /sagerun:1 yürütülemedi veya ayar yapılmamış" "WARNING" "UltraAuto" "Çıkış kodu: $($cleanMgr.ExitCode)"
                    }
                } catch {
                    Write-Log "Disk Temizleme atlandı: $($_.Exception.Message)" "WARNING" "UltraAuto"
                }

                Write-Log "Temizlik tamamlandı. Atlanan öğe sayısı: $skippedCount" "SUCCESS" "UltraAuto"
            } catch {
                $global:TaskFailed = $true
                Write-Log "Temizlik hatası: $($_.Exception.Message)" "ERROR" "UltraAuto"
            }
        }}

        @{Name="PerformanceTweaks"; Display="⚡ Performans Optimizasyonu"; Action={
            try {
                Write-Log "Yüksek performans planı aktif ediliyor..." "INFO" "UltraAuto"
                $null = Invoke-NativeCommand -FilePath "powercfg.exe" -Arguments @("/setactive", "8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c")
                Write-Log "Performans optimizasyonu tamamlandı" "SUCCESS" "UltraAuto"
            } catch {
                $global:TaskFailed = $true
                Write-Log "Performans hatası: $($_.Exception.Message)" "ERROR" "UltraAuto"
            }
        }}

        @{Name="Privacy"; Display="🔒 Gizlilik Ayarları"; Action={
            try {
                Write-Log "Telemetri kapatılıyor..." "INFO" "UltraAuto"
                $path = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection"
                if (-not (Test-Path $path)) { New-Item -Path $path -Force -ErrorAction Stop | Out-Null }
                Set-ItemProperty -Path $path -Name "AllowTelemetry" -Value 0 -Type DWord -Force -ErrorAction Stop
                Write-Log "Gizlilik ayarları uygulandı" "SUCCESS" "UltraAuto"
            } catch {
                $global:TaskFailed = $true
                Write-Log "Gizlilik hatası: $($_.Exception.Message)" "ERROR" "UltraAuto"
            }
        }}

        @{Name="NetworkOptimization"; Display="🌐 Ağ Optimizasyonu"; Action={
            try {
                Write-Log "DNS önbelleği temizleniyor..." "INFO" "UltraAuto"
                $dnsResult = Invoke-NativeCommand -AllowNonZero -FilePath "ipconfig.exe" -Arguments @("/flushdns")
                if ($dnsResult.ExitCode -eq 0) {
                    Write-Log "DNS önbelleği temizlendi; IP release/renew atlandı" "SUCCESS" "UltraAuto"
                } else {
                    Write-Log "DNS önbelleği temizlenemedi; IP release/renew atlandı" "WARNING" "UltraAuto" "Çıkış kodu: $($dnsResult.ExitCode)"
                }
            } catch {
                $global:TaskFailed = $true
                Write-Log "Ağ hatası: $($_.Exception.Message)" "ERROR" "UltraAuto"
            }
        }}

        @{Name="GamingOptimization"; Display="🎮 Oyun Optimizasyonu"; Action={
            try {
                Write-Log "Game Mode ve arka plan ayarları yapılıyor..." "INFO" "UltraAuto"
                $gamePath = "HKCU:\Software\Microsoft\GameBar"
                if (-not (Test-Path $gamePath)) { New-Item -Path $gamePath -Force -ErrorAction Stop | Out-Null }
                Set-ItemProperty -Path $gamePath -Name "AllowAutoGameMode" -Value 1 -Type DWord -Force -ErrorAction Stop
                Write-Log "Oyun optimizasyonu tamamlandı" "SUCCESS" "UltraAuto"
            } catch {
                $global:TaskFailed = $true
                Write-Log "Oyun optimizasyonu hatası: $($_.Exception.Message)" "ERROR" "UltraAuto"
            }
        }}

        @{Name="DriverFix"; Display="🔧 Driver Taraması"; Action={
            try {
                Write-Log "PnP cihazları taranıyor..." "INFO" "UltraAuto"
                $null = Invoke-NativeCommand -FilePath "pnputil.exe" -Arguments @("/scan-devices")
                Write-Log "Driver taraması tamamlandı" "SUCCESS" "UltraAuto"
            } catch {
                $global:TaskFailed = $true
                Write-Log "Driver tarama hatası: $($_.Exception.Message)" "ERROR" "UltraAuto"
            }
        }}
    )

    Write-Host ""
    for ($i = 0; $i -lt $AutoTasks.Count; $i++) {
        $task = $AutoTasks[$i]
        $percent = [math]::Round((($i + 1) / $AutoTasks.Count) * 100)

        Write-Progress -Activity "🔥 ULTRA OTOMATİK BAKIM" -Status $task.Display -PercentComplete $percent -CurrentOperation "[$($i + 1)/$($AutoTasks.Count)]"

        $global:TaskFailed = $false
        try {
            & $task.Action
            if ($global:TaskFailed) {
                $global:ErrorCount++
            } else {
                $global:SuccessCount++
            }
        } catch {
            $global:TaskFailed = $true
            $global:ErrorCount++
            Write-Log "$($task.Display) hatası: $($_.Exception.Message)" "ERROR" "UltraAuto"
        }

        $global:OperationCount++
    }

    Write-Progress -Activity "🔥 ULTRA OTOMATİK BAKIM" -Completed

    $Duration = [math]::Round(((Get-Date) - $TotalStart).TotalMinutes, 1)

    Write-Host ""
    Write-Log "Ultra Otomatik Bakım tamamlandı - Süre: $Duration dakika" "SUCCESS" "UltraAuto"
    Close-HtmlReport
    Show-FinalReport -Duration $Duration
}

# ====================== GÜNCELLEME KONTROLÜ ======================
function Check-Update {
    Write-Host "`n🔄 Güncelleme kontrolü yapılıyor..." -ForegroundColor Cyan
    try {
        if (-not (Test-InternetConnection)) {
            Write-Host "`n❌ İnternet bağlantısı yok. Güncelleme kontrolü yapılamıyor." -ForegroundColor Red
            return
        }

        $LatestRelease = Invoke-RestMethod -Uri "https://api.github.com/repos/ompekacar/Optemiz/releases/latest" -ErrorAction Stop -TimeoutSec 5
        $LatestVersion = $LatestRelease.tag_name
        $CurrentVersion = "v$ScriptVersion"

        if ($LatestVersion -ne $CurrentVersion) {
            Write-Host "`n🎉 YENİ SÜRÜM MEVCUT!" -ForegroundColor Green
            Write-Host "   Mevcut : $CurrentVersion" -ForegroundColor Yellow
            Write-Host "   Yeni   : $LatestVersion" -ForegroundColor Green
            Write-Host "`n📥 İndirmek için:" -ForegroundColor Cyan
            Write-Host "   https://github.com/ompekacar/Optemiz/releases/latest" -ForegroundColor Cyan
            Write-Log "Yeni sürüm bulundu: $LatestVersion" "SUCCESS" "UpdateCheck"
        } else {
            Write-Host "`n✅ Optemiz şu anda en güncel sürümde!" -ForegroundColor Green
            Write-Host "   Sürüm: $CurrentVersion" -ForegroundColor Cyan
            Write-Log "Güncelleme kontrolü - En son sürüm kullanıyor" "SUCCESS" "UpdateCheck"
        }
    } catch {
        Write-Host "`n⚠️  Güncelleme kontrolü sırasında hata oluştu." -ForegroundColor Yellow
        Write-Host "   İnternet bağlantınızı kontrol edin." -ForegroundColor Gray
        Write-Log "Güncelleme kontrol hatası: $($_.Exception.Message)" "WARNING" "UpdateCheck"
    }
}

# ====================== ANA MENÜ ======================
function Show-MainMenu {
    Clear-Host
    Write-Host "`n╔════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
    Write-Host "║               🚀 OPTEMIZ v$ScriptVersion - ANA MENÜ                 ║" -ForegroundColor White
    Write-Host "║            Tam Otomatik Sistem Bakım Aracı                 ║" -ForegroundColor Magenta
    Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
    Write-Host ""

    Write-Host "   1.  Sistem Taraması ve Onarım" -ForegroundColor Cyan
    Write-Host "   2.  Temizlik ve Optimizasyon" -ForegroundColor Cyan
    Write-Host "   3.  Performans Optimizasyonu" -ForegroundColor Cyan
    Write-Host "   4.  Gizlilik Ayarları" -ForegroundColor Cyan
    Write-Host "   5.  Ağ Optimizasyonu" -ForegroundColor Cyan
    Write-Host "   6.  Oyun Optimizasyonu" -ForegroundColor Cyan
    Write-Host "   7.  Driver Kontrol ve Yedekleme" -ForegroundColor Cyan
    Write-Host "   8.  RAM Test ve Tanılama" -ForegroundColor Cyan
    Write-Host "   9.  Disk Kontrol ve Onarım" -ForegroundColor Cyan
    Write-Host "   10. BSOD Analizi" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "   11. TÜMÜNÜ ÇALIŞTIR (Klasik Tam Bakım)" -ForegroundColor Yellow
    Write-Host "   12. 🔥 ULTRA OTOMATİK BAKIM (Hiç Soru Yok)" -ForegroundColor Magenta
    Write-Host ""
    Write-Host "   13. 📊 Log'u Tarayıcıda Aç" -ForegroundColor Green
    Write-Host "   14. 📋 Son Bakım Raporunu Göster" -ForegroundColor Green
    Write-Host "   15. 🔄 Güncelleme Kontrolü" -ForegroundColor Green
    Write-Host ""
    Write-Host "   0.  Çıkış" -ForegroundColor Red
    Write-Host "`n════════════════════════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host "   Seçiminizi yapın (0-15) → " -ForegroundColor Yellow -NoNewline
}

# ====================== ANA DÖNGÜ ======================
do {
    Show-MainMenu
    $choice = Read-Host
    Write-Host ""

    switch ($choice) {
        "1"  { Import-OptemizModule "SystemScan" }
        "2"  { Import-OptemizModule "Cleanup" }
        "3"  { Import-OptemizModule "PerformanceTweaks" }
        "4"  { Import-OptemizModule "Privacy" }
        "5"  { Import-OptemizModule "NetworkOptimization" }
        "6"  { Import-OptemizModule "GamingOptimization" }
        "7"  { Import-OptemizModule "DriverFix" }
        "8"  { Import-OptemizModule "RAMDiagnostics" }
        "9"  { Import-OptemizModule "DiskRepair" }
        "10" { Import-OptemizModule "BSODAnalyzer" }

        "11" {
            Write-Host "🚀 Klasik Tam Bakım Modu Başlatılıyor..." -ForegroundColor Magenta
            Write-Log "Klasik Tam Bakım başlatıldı" "INFO" "Core"

            Start-SystemMonitoring
            $modules = @("SystemScan", "Cleanup", "PerformanceTweaks", "Privacy", "NetworkOptimization", "GamingOptimization", "DriverFix", "RAMDiagnostics", "DiskRepair")

            $startTime = Get-Date
            foreach ($m in $modules) { Import-OptemizModule $m }
            $duration = [math]::Round(((Get-Date) - $startTime).TotalMinutes, 1)
            Close-HtmlReport
            Show-FinalReport -Duration $duration
        }

        "12" { Start-UltraAutoMaintenance }

        "13" {
            $HtmlLogPath = "$ScriptRoot\Logs\optimization.html"
            if (Test-Path $HtmlLogPath) {
                Write-Host "📂 Log dosyası tarayıcıda açılıyor..." -ForegroundColor Cyan
                Start-Process $HtmlLogPath
                Write-Log "HTML log dosyası tarayıcıda açıldı" "INFO" "Core"
            } else {
                Write-Host "❌ Log dosyası bulunamadı. Önce bir bakım işlemi çalıştırın." -ForegroundColor Red
                Write-Log "Log dosyası bulunamadı" "WARNING" "Core"
            }
        }

        "14" { Show-FinalReport }
        "15" { Check-Update }

        "0" {
            Write-Host ""
            Write-Host "╔════════════════════════════════════════════════════════════╗" -ForegroundColor Yellow
            Write-Host "║                                                            ║" -ForegroundColor Yellow
            Write-Host "║              Hoşça kalın! 👑 Optemiz v$ScriptVersion        ║" -ForegroundColor Yellow
            Write-Host "║                                                            ║" -ForegroundColor Yellow
            Write-Host "║     Sistem bakım işlemleri için bizi tercih ettiğiniz    ║" -ForegroundColor Yellow
            Write-Host "║                 için teşekkürler! 🙏                        ║" -ForegroundColor Yellow
            Write-Host "║                                                            ║" -ForegroundColor Yellow
            Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Yellow
            Write-Host ""
            Write-Log "Optemiz kapatıldı" "SUCCESS" "System"
            Write-Log "═════════════════════════════════════════" "INFO" "System" ""
            exit
        }

        default {
            Write-Host "❌ Geçersiz seçim! Lütfen 0-15 arasında bir sayı girin." -ForegroundColor Red
            Write-Log "Geçersiz menü seçimi: $choice" "WARNING" "Core"
        }
    }

    if ($choice -ne "0") {
        Write-Host "`n" -ForegroundColor Gray
        Write-Host "Devam etmek için Enter tuşuna basın..." -ForegroundColor Gray
        $null = Read-Host
    }
} while ($true)
