# =============================================
# Optemiz.ps1 - ANA SCRIPT v2.1.6
# =============================================

$ScriptVersion = "2.1.6"
$ScriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$ModulePath = "$ScriptRoot\Modules"

if (-not (Test-Path "$ModulePath\Utils.ps1")) {
    Write-Host "`n❌ HATA: Utils.ps1 bulunamadı!" -ForegroundColor Red
    Start-Sleep -Seconds 3
    exit 1
}

. "$ModulePath\Utils.ps1"

chcp 65001 | Out-Null
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

Write-Log "Optemiz v$ScriptVersion başlatıldı" "SUCCESS" "Core"

Clear-Host
Write-Host "`n╔════════════════════════════════════════════════════════════╗" -ForegroundColor Green
Write-Host "║           🚀 OPTEMIZ v$ScriptVersion                                    ║" -ForegroundColor White
Write-Host "║          Güçlü ve Tam Otomatik Sistem Bakım Aracı          ║" -ForegroundColor Magenta
Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Green
Write-Host "   Geliştirici : Grok & Oğuz" -ForegroundColor DarkCyan
Write-Host "   Versiyon    : $ScriptVersion | Tarih: $(Get-Date -Format 'dd.MM.yyyy')" -ForegroundColor DarkCyan
Write-Host ""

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
        Write-Log "$ModuleName.ps1 dosyası bulunamadı" "ERROR" "Core"
        return $false
    }
}

function Show-FinalReport {
    param([double]$Duration = 0)
    try {
        Start-Sleep -Seconds 2
        $End = Get-SystemSnapshot

        $cpuUsage = "Ölçülemedi"
        try {
            $samples = @()
            for ($i = 0; $i -lt 2; $i++) {
                $c = Get-Counter '\Processor(_Total)\% Processor Time' -ErrorAction SilentlyContinue
                if ($c -and $c.CounterSamples) { $samples += $c.CounterSamples[0].CookedValue }
                Start-Sleep -Milliseconds 400
            }
            if ($samples.Count -gt 0) { $cpuUsage = [math]::Round(($samples | Measure-Object -Average).Average, 1) }
        } catch { }

        if ($cpuUsage -eq "Ölçülemedi") {
            try {
                $cpu = Get-CimInstance Win32_Processor -ErrorAction Stop | Measure-Object -Property LoadPercentage -Average
                if ($null -ne $cpu.Average) { $cpuUsage = [math]::Round($cpu.Average, 1) }
            } catch { }
        }

        Clear-Host
        Write-Host "`n╔════════════════════════════════════════════════════════════╗" -ForegroundColor Green
        Write-Host "║               🚀 OPTEMIZ BAKIM RAPORU v$ScriptVersion             ║" -ForegroundColor Green
        Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Green
        Write-Host "📅 Tarih: $(Get-Date -Format 'dd MMMM yyyy - HH:mm')"
        Write-Host "⏱️ Süre: $Duration dakika"

        if ($global:StartSnapshot -and $global:StartSnapshot.TotalRAM_GB -gt 0) {
            Write-Host "═══════════════════ ÖNCESİ - SONRASI KARŞILAŞTIRMASI ═════════════════════" -ForegroundColor Yellow
            $ramFreeBefore = $global:StartSnapshot.FreeRAM_GB
            $ramFreeAfter = $End.FreeRAM_GB
            $ramUsedBefore = $global:StartSnapshot.UsedRAM_Percent
            $ramUsedAfter = $End.UsedRAM_Percent
            $ramFreeDiff = [math]::Round($ramFreeAfter - $ramFreeBefore, 2)

            Write-Host "🧠 MEMORY (RAM) | Toplam: $($End.TotalRAM_GB) GB"
            Write-Host "   Boş RAM Öncesi : $ramFreeBefore GB" -ForegroundColor Yellow
            Write-Host "   Boş RAM Sonrası: $ramFreeAfter GB" -ForegroundColor Cyan
            Write-Host "   Kullanım Öncesi : %$ramUsedBefore" -ForegroundColor Yellow
            Write-Host "   Kullanım Sonrası: %$ramUsedAfter" -ForegroundColor Cyan
            if ($ramFreeDiff -gt 0.05) { Write-Host "   Boş RAM Kazancı : +$ramFreeDiff GB" -ForegroundColor Green }
            elseif ($ramFreeDiff -lt -0.05) { Write-Host "   Boş RAM Değişimi: $ramFreeDiff GB" -ForegroundColor Yellow }
            else { Write-Host "   Boş RAM: Neredeyse aynı" -ForegroundColor Gray }

            $diskBefore = $global:StartSnapshot.FreeDiskSpace_GB
            $diskAfter = $End.FreeDiskSpace_GB
            if ($null -ne $diskBefore -and $null -ne $diskAfter) {
                $diskGain = [math]::Round($diskAfter - $diskBefore, 2)
                $systemDrive = if ($End.SystemDrive) { $End.SystemDrive } else { $global:StartSnapshot.SystemDrive }
                Write-Host "💾 DISK ($systemDrive)"
                Write-Host "   Öncesi : $diskBefore GB boş" -ForegroundColor Yellow
                Write-Host "   Sonrası: $diskAfter GB boş" -ForegroundColor Cyan
                if ($diskGain -gt 0.01) { Write-Host "   Kazanç : +$diskGain GB" -ForegroundColor Green }
                elseif ($diskGain -lt -0.01) { Write-Host "   Değişim: $diskGain GB" -ForegroundColor Yellow }
                else { Write-Host "   Değişim: Değişmedi" -ForegroundColor Gray }
            }
        }

        Write-Host ""
        if ($cpuUsage -eq "Ölçülemedi") {
            Write-Host "⚙️ CPU KULLANIMI: $cpuUsage" -ForegroundColor Yellow
        } else {
            Write-Host "⚙️ CPU KULLANIMI: $cpuUsage %" -ForegroundColor Green
        }
        Write-Host ""
        if ($global:OperationCount -le 0) {
            Write-Host "ℹ️ Bu oturum için otomatik bakım özeti bulunmuyor." -ForegroundColor Cyan
            Write-Log "Rapor gösterildi; otomatik bakım özeti bulunmuyor" "INFO" "Optemiz"
        } elseif ($global:ErrorCount -gt 0) {
            Write-Host "⚠️ Bakım tamamlandı; başarısız veya eksik görevler var." -ForegroundColor Red
            Write-Log "Final rapor gösterildi; başarısız/eksik görev: $($global:ErrorCount)" "WARNING" "Optemiz"
        } elseif ($global:WarningCount -gt 0) {
            Write-Host "⚠️ Bakım tamamlandı; uyarılar var." -ForegroundColor Yellow
            Write-Log "Final rapor gösterildi; uyarı: $($global:WarningCount)" "WARNING" "Optemiz"
        } else {
            Write-Host "✅ Bakım tamamlandı!" -ForegroundColor Green
            Write-Log "Final rapor gösterildi" "SUCCESS" "Optemiz"
        }
    } catch { Write-Log "Final rapor hatası: $($_.Exception.Message)" "ERROR" "Optemiz" }
}

function Start-UltraAutoMaintenance {
    $global:OperationCount = 0
    $global:SuccessCount = 0
    $global:WarningCount = 0
    $global:ErrorCount = 0
    $global:TaskFailed = $false
    $global:TaskWarning = $false
    Reset-HtmlReport
    Clear-Host
    Write-Host "🔥 ULTRA OTOMATİK BAKIM BAŞLATILIYOR" -ForegroundColor Red
    Start-SystemMonitoring
    $TotalStart = Get-Date

    $AutoTasks = @(
        @{Name="SystemScan"; Action={
            try {
                Write-Log "SFC taraması başlatılıyor..." "INFO" "UltraAuto"
                $sfc = Invoke-NativeCommand -AllowNonZero -FilePath "sfc.exe" -Arguments @("/scannow")
                $sfcOutcome = Get-OptemizSfcOutcome -ExitCode $sfc.ExitCode -Output $sfc.Output
                Write-Log $sfcOutcome.Message $sfcOutcome.Level "UltraAuto" $sfc.Output
                if ($sfc.ExitCode -ne 0) {
                    $global:TaskFailed = $true
                } elseif ($sfcOutcome.Level -ne "SUCCESS") {
                    $global:TaskWarning = $true
                }

                Write-Log "DISM Kontrolü yapılıyor..." "INFO" "UltraAuto"
                $dism = Invoke-NativeCommand -AllowNonZero -FilePath "DISM.exe" -Arguments @("/Online", "/Cleanup-Image", "/CheckHealth")
                if ($dism.ExitCode -ne 0) {
                    $global:TaskFailed = $true
                    Write-Log "DISM kontrolü başarısız; çıkış kodu: $($dism.ExitCode)" "WARNING" "UltraAuto" $dism.Output
                } elseif ($dism.Output -match "(?i)(No component store corruption detected|Bileşen deposunda bozulma algılanmadı)") {
                    Write-Log "DISM: Bileşen deposunda bozulma saptanmadı" "SUCCESS" "UltraAuto"
                } else {
                    $global:TaskWarning = $true
                    Write-Log "DISM sonucu temiz olarak doğrulanamadı; otomatik onarım yapılmadı" "WARNING" "UltraAuto" $dism.Output
                }
            } catch { $global:TaskFailed = $true; Write-Log "Sistem taraması hatası: $($_.Exception.Message)" "ERROR" "UltraAuto" }
        }}
        @{Name="Cleanup"; Action={
            try {
                $cleanup = Invoke-OptemizTempCleanup

                if ($cleanup.InUseCount -gt 0) {
                    $inUseDetails = $cleanup.InUseItems -join [Environment]::NewLine
                    Write-Log "Kullanımda olan geçici öğe güvenlik için atlandı: $($cleanup.InUseCount)" "INFO" "UltraAuto" $inUseDetails
                }
                if ($cleanup.OtherSkippedCount -gt 0) {
                    $skippedDetails = $cleanup.OtherSkippedItems -join [Environment]::NewLine
                    $global:TaskWarning = $true
                    Write-Log "Temizlikte güvenlik veya erişim nedeniyle atlanan öğe: $($cleanup.OtherSkippedCount)" "WARNING" "UltraAuto" $skippedDetails
                } elseif ($cleanup.InUseCount -eq 0) {
                    Write-Log "Geçici dosya temizliği tamamlandı; kaldırılan öğe: $($cleanup.RemovedCount)" "SUCCESS" "UltraAuto"
                }
            } catch { $global:TaskFailed = $true; Write-Log "Temizlik hatası: $($_.Exception.Message)" "ERROR" "UltraAuto" }
        }}
        @{Name="Network"; Action={
            try {
                $dns = Invoke-NativeCommand -AllowNonZero -FilePath "ipconfig.exe" -Arguments @("/flushdns")
                if ($dns.ExitCode -eq 0) {
                    Write-Log "DNS önbelleği temizlendi; IP release/renew atlandı" "SUCCESS" "UltraAuto"
                } else {
                    $global:TaskFailed = $true
                    Write-Log "DNS önbelleği temizlenemedi; çıkış kodu: $($dns.ExitCode)" "WARNING" "UltraAuto" $dns.Output
                }
            }
            catch { $global:TaskFailed=$true; Write-Log "Ağ hatası: $($_.Exception.Message)" "ERROR" "UltraAuto" }
        }}
        @{Name="Driver"; Action={
            try {
                $driver = Invoke-NativeCommand -AllowNonZero -FilePath "pnputil.exe" -Arguments @("/scan-devices")
                if ($driver.ExitCode -eq 0) {
                    Write-Log "Driver taraması tamamlandı" "SUCCESS" "UltraAuto" $driver.Output
                } else {
                    $global:TaskFailed = $true
                    Write-Log "Driver taraması başarısız; çıkış kodu: $($driver.ExitCode)" "WARNING" "UltraAuto" $driver.Output
                }
            }
            catch { $global:TaskFailed=$true; Write-Log "Driver tarama hatası: $($_.Exception.Message)" "ERROR" "UltraAuto" }
        }}
    )

    foreach ($task in $AutoTasks) {
        $global:TaskFailed = $false
        $global:TaskWarning = $false
        try {
            & $task.Action
            if ($global:TaskFailed) { $global:ErrorCount++ }
            elseif ($global:TaskWarning) { $global:WarningCount++ }
            else { $global:SuccessCount++ }
        }
        catch { $global:ErrorCount++; Write-Log "$($task.Name) hatası: $($_.Exception.Message)" "ERROR" "UltraAuto" }
        $global:OperationCount++
    }

    $Duration=[math]::Round(((Get-Date)-$TotalStart).TotalMinutes,1)
    if ($global:ErrorCount -gt 0) {
        Write-Log "Ultra Otomatik Bakım tamamlandı; başarısız/eksik görev: $($global:ErrorCount) - Süre: $Duration dakika" "WARNING" "UltraAuto"
    } elseif ($global:WarningCount -gt 0) {
        Write-Log "Ultra Otomatik Bakım tamamlandı; uyarı: $($global:WarningCount) - Süre: $Duration dakika" "WARNING" "UltraAuto"
    } else {
        Write-Log "Ultra Otomatik Bakım tamamlandı - Süre: $Duration dakika" "SUCCESS" "UltraAuto"
    }
    Show-FinalReport -Duration $Duration
    Close-HtmlReport
}

function Check-Update {
    try {
        if (-not (Test-InternetConnection)) { Write-Host "İnternet bağlantısı yok." -ForegroundColor Red; return }
        $latest = Invoke-RestMethod -Uri "https://api.github.com/repos/ompekacar/Optemiz/releases/latest" -TimeoutSec 5 -ErrorAction Stop
        $latestTag = [string]$latest.tag_name
        if ($latestTag -notmatch '^v?(\d+\.\d+(?:\.\d+){0,2})$') { throw "Geçersiz sürüm etiketi: $latestTag" }

        $latestVersion = [version]$Matches[1]
        $currentVersion = [version]$ScriptVersion

        if ($latestVersion -gt $currentVersion) {
            Write-Host "Yeni sürüm: v$latestVersion" -ForegroundColor Green
        } elseif ($latestVersion -lt $currentVersion) {
            Write-Host "Kurulu sürüm (v$currentVersion), GitHub'daki son yayımdan (v$latestVersion) daha yeni." -ForegroundColor Cyan
        } else {
            Write-Host "En güncel sürüm kullanılıyor: v$ScriptVersion" -ForegroundColor Green
        }
    } catch { Write-Log "Güncelleme kontrol hatası: $($_.Exception.Message)" "WARNING" "UpdateCheck" }
}

function Show-MainMenu {
    Clear-Host
    Write-Host "`n╔════════════════════════════════════════════════════════════╗" -ForegroundColor Green
    Write-Host "║               🚀 OPTEMIZ v$ScriptVersion - ANA MENÜ                 ║" -ForegroundColor White
    Write-Host "║            Tam Otomatik Sistem Bakım Aracı                 ║" -ForegroundColor Magenta
    Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Green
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
    Write-Host "   12. 🔥 ULTRA OTOMATİK BAKIM (Tarama, Temizlik, DNS, Sürücü)" -ForegroundColor Magenta
    Write-Host ""
    Write-Host "   13. 📊 Log'u Tarayıcıda Aç" -ForegroundColor Green
    Write-Host "   14. 📋 Son Bakım Raporunu Göster" -ForegroundColor Green
    Write-Host "   15. 🔄 Güncelleme Kontrolü" -ForegroundColor Green
    Write-Host "   16. ↩️  Son Optemiz Ayar Değişikliklerini Geri Al" -ForegroundColor DarkCyan
    Write-Host ""
    Write-Host "   0.  Çıkış" -ForegroundColor Red
    Write-Host ""
    Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor DarkGray
    Write-Host "   Seçiminizi yapın (0-16) →"
}

do {
    Show-MainMenu
    $choice = Read-Host "Seçiminiz"
    switch ($choice) {
        "1" { Import-OptemizModule "SystemScan" }
        "2" { Import-OptemizModule "Cleanup" }
        "3" { Import-OptemizModule "PerformanceTweaks" }
        "4" { Import-OptemizModule "Privacy" }
        "5" { Import-OptemizModule "NetworkOptimization" }
        "6" { Import-OptemizModule "GamingOptimization" }
        "7" { Import-OptemizModule "DriverFix" }
        "8" { Import-OptemizModule "RAMDiagnostics" }
        "9" { Import-OptemizModule "DiskRepair" }
        "10" { Import-OptemizModule "BSODAnalyzer" }
        "11" { Reset-HtmlReport; Start-SystemMonitoring; foreach($m in @("SystemScan","Cleanup","PerformanceTweaks","Privacy","NetworkOptimization","GamingOptimization","DriverFix","RAMDiagnostics","DiskRepair")){Import-OptemizModule $m}; Show-FinalReport; Close-HtmlReport }
        "12" { Start-UltraAutoMaintenance }
        "13" { Open-HtmlReport }
        "14" { Show-FinalReport }
        "15" { Check-Update }
        "16" { [void](Restore-OptemizChanges) }
        "0" { Write-Log "Optemiz kapatıldı" "SUCCESS" "System"; exit }
        default { Write-Host "Geçersiz seçim" -ForegroundColor Red }
    }
    if ($choice -ne "0") {
        Write-Host "`nDevam etmek için Enter'a basın" -ForegroundColor DarkGray -NoNewline
        [void][Console]::ReadLine()
    }
} while($true)
