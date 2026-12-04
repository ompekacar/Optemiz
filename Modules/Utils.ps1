# =============================================
# Utils.ps1 - Optemiz v2.1.5
# Admin kontrol, error handling, merkezi menü
# =============================================

$LogFolder = "$PSScriptRoot\..\Logs"
$BackupRoot = "$PSScriptRoot\..\Backups"

if (-not (Test-Path $LogFolder)) { New-Item -Path $LogFolder -ItemType Directory -Force | Out-Null }
if (-not (Test-Path $BackupRoot)) { New-Item -Path $BackupRoot -ItemType Directory -Force | Out-Null }

$LogPath = "$LogFolder\optimization.log"
$HtmlLogPath = "$LogFolder\optimization.html"
$RunID = Get-Date -Format "yyyyMMdd_HHmmss"

# ====================== ADMIN KONTROL ======================
function Test-AdminRights {
    try {
        $isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
            [Security.Principal.WindowsBuiltInRole] "Administrator"
        )
        return $isAdmin
    } catch {
        return $false
    }
}

if (-not (Test-AdminRights)) {
    Write-Host "`n❌ HATA: Bu script Yönetici (Administrator) yetkisiyle çalıştırılmalıdır!" -ForegroundColor Red
    Write-Host "   Lütfen Start-Optemiz.bat dosyasını 'Yönetici olarak çalıştır' seçeneğiyle açın." -ForegroundColor Yellow
    Write-Host "`n   veya PowerShell'i Yönetici modunda açıp, şunu yazın:" -ForegroundColor Cyan
    Write-Host "   powershell -NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`"" -ForegroundColor Gray
    Start-Sleep -Seconds 3
    exit 1
}

# ====================== YENİ RAPOR BAŞLIĞI ======================
$HtmlHeader = @"
<!DOCTYPE html>
<html lang="tr">
<head>
    <meta charset="UTF-8">
    <title>Optemiz v$ScriptVersion - Bakım Raporu</title>
    <style>
        body { font-family: 'Segoe UI', Consolas, monospace; background: #0f1620; color: #e0f0ff; margin: 20px; }
        h1 { color: #00ffaa; text-align: center; }
        h2 { color: #00ddff; margin-top: 30px; border-bottom: 2px solid #00ddff; padding-bottom: 10px; }
        .subtitle { text-align: center; color: #88ccff; margin-bottom: 20px; }
        .summary-box { background: #162050; border-left: 4px solid #00ffaa; padding: 15px; margin: 20px 0; border-radius: 5px; }
        .summary-box .label { color: #88ccff; font-weight: bold; }
        .summary-box .value { color: #00ffaa; font-size: 1.2em; }
        table { width: 95%; margin: 20px auto; border-collapse: collapse; background: #1a2333; }
        th, td { padding: 12px 10px; text-align: left; border-bottom: 1px solid #334455; }
        th { background: #00aaff; color: #000; font-weight: bold; }
        tr:nth-child(even) { background: #162038; }
        .success { color: #00ff88; font-weight: bold; }
        .warning { color: #ffcc00; }
        .error { color: #ff6666; }
        .info { color: #66ddff; }
        .footer { text-align: center; margin-top: 40px; color: #666; font-size: 12px; border-top: 1px solid #334455; padding-top: 20px; }
    </style>
</head>
<body>
    <h1>🚀 Optemiz v$ScriptVersion - Bakım Raporu</h1>
    <p class="subtitle">Çalıştırma ID: $RunID | Tarih: $(Get-Date -Format "dd MMMM yyyy HH:mm:ss")</p>
    <table>
        <tr>
            <th>Zaman</th>
            <th>Seviye</th>
            <th>Modül</th>
            <th>Mesaj</th>
        </tr>
"@

$HtmlHeader | Out-File -FilePath $HtmlLogPath -Encoding UTF8 -Force

# ====================== GELIŞTIRILMIŞ LOGGING ======================
function Write-Log {
    param(
        [string]$Message,
        [string]$Level = "INFO",
        [string]$Module = "Optemiz",
        [string]$AdditionalInfo = ""
    )

    try {
        $Time = Get-Date -Format "HH:mm:ss"
        $LogEntry = "[$Time] [$Level] [$Module] $Message"
        if ($AdditionalInfo) { $LogEntry += " | $AdditionalInfo" }

        Add-Content -Path $LogPath -Value $LogEntry -Encoding UTF8 -Force

        $Class = switch ($Level) {
            "SUCCESS" { "success" }
            "WARNING" { "warning" }
            "ERROR"   { "error" }
            default   { "info" }
        }

        $HtmlLine = "<tr><td>$Time</td><td class='$Class'>$Level</td><td>$Module</td><td>$Message</td></tr>"
        $HtmlLine | Add-Content -Path $HtmlLogPath -Encoding UTF8 -Force

        switch ($Level) {
            "SUCCESS" { Write-Host "✓ [$Module] $Message" -ForegroundColor Green }
            "ERROR"   { Write-Host "✗ [$Module] $Message" -ForegroundColor Red }
            "WARNING" { Write-Host "! [$Module] $Message" -ForegroundColor Yellow }
            default   { Write-Host "→ [$Module] $Message" -ForegroundColor Cyan }
        }
    } catch {
        Write-Host "⚠️  Logging hatası: $($_.Exception.Message)" -ForegroundColor Yellow
    }
}

# ====================== NATIVE COMMANDS ======================
function Invoke-NativeCommand {
    param(
        [Parameter(Mandatory = $true)]
        [string]$FilePath,

        [string[]]$Arguments = @()
    )

    $output = & $FilePath @Arguments 2>&1
    $exitCode = $LASTEXITCODE

    if ($exitCode -ne 0) {
        $details = ($output | Out-String).Trim()
        throw "$FilePath başarısız oldu. Çıkış kodu: $exitCode. $details"
    }

    return $output
}

# ====================== REGISTRY BACKUP ======================
function Backup-Registry {
    param([string]$ModuleName = "General")

    try {
        $Date = Get-Date -Format "yyyyMMdd_HHmm"
        $Path = "$BackupRoot\Registry_${ModuleName}_$Date.reg"

        if (Test-Path $BackupRoot) {
            reg export HKCU "$Path" /y 2>&1 | Out-Null
            if (Test-Path $Path) {
                Write-Log "Registry yedeği alındı" "SUCCESS" $ModuleName $Path
                return $Path
            } else {
                Write-Log "Registry yedeği oluşturulamadı" "WARNING" $ModuleName
                return $null
            }
        }
    } catch {
        Write-Log "Registry yedekleme hatası: $($_.Exception.Message)" "ERROR" $ModuleName
        return $null
    }
}

# ====================== INTERNET BAĞLANTISI KONTROLÜ ======================
function Test-InternetConnection {
    try {
        Invoke-WebRequest -Uri "https://api.github.com" -UseBasicParsing -TimeoutSec 5 -ErrorAction Stop | Out-Null
        return $true
    } catch {
        return $false
    }
}

# ====================== MERKEZI MENÜ SISTEMI ======================
function Show-ModuleMenu {
    param(
        [string]$Title,
        [hashtable]$Options,
        [scriptblock]$ActionBlock
    )

    do {
        Clear-Host
        Write-Host "`n╔════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
        Write-Host "║  $Title" -ForegroundColor Cyan
        Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
        Write-Host ""

        $Options.GetEnumerator() | Sort-Object { [int]$_.Key } | ForEach-Object {
            Write-Host "   $($_.Key). $($_.Value)" -ForegroundColor Yellow
        }

        Write-Host "   0. Ana Menüye Dön" -ForegroundColor Red
        Write-Host "`n" -ForegroundColor Cyan
        $choice = Read-Host "   Seçiminiz"

        if ($choice -eq "0") { break }

        if ($Options.ContainsKey($choice)) {
            try {
                & $ActionBlock $choice
            } catch {
                Write-Log "Menü işlemi hatası: $($_.Exception.Message)" "ERROR" $Title
                Write-Host "`n❌ Bir hata oluştu. Lütfen daha sonra tekrar deneyiniz." -ForegroundColor Red
            }
        } else {
            Write-Host "`n❌ Geçersiz seçim! Lütfen 0-$($Options.Count) arasında seçim yapın." -ForegroundColor Red
        }

        if ($choice -ne "0") {
            Read-Host "`nDevam etmek için Enter tuşuna basın..."
        }
    } while ($true)
    Clear-Host
}

# ====================== SAFE DOSYA SILME ======================
function Remove-FileSafely {
    param(
        [string]$Path,
        [string]$Description = "",
        [bool]$Force = $false
    )

    if (-not (Test-Path $Path)) {
        return @{ Success = $false; Message = "Dosya/klasör bulunamadı: $Path"; Removed = 0 }
    }

    try {
        $items = Get-ChildItem -Path $Path -Recurse -Force -ErrorAction SilentlyContinue
        $itemCount = @($items).Count

        if ($itemCount -gt 0 -and -not $Force) {
            Write-Host "`n⚠️  UYARI: $itemCount dosya/klasör silinecek." -ForegroundColor Yellow
            if ($Description) { Write-Host "   ($Description)" -ForegroundColor Yellow }
            Write-Host "   Bu işlem geri döndürülemez!" -ForegroundColor Red
            $confirm = Read-Host "   Emin misiniz? (E/H)"

            if ($confirm -notmatch '^[Ee]$') {
                Write-Log "Silme işlemi kullanıcı tarafından iptal edildi" "WARNING"
                return @{ Success = $false; Message = "İşlem iptal edildi"; Removed = 0 }
            }
        }

        Remove-Item -Path $Path -Recurse -Force -ErrorAction Stop
        Write-Log "Dosyalar silindi: $itemCount item" "SUCCESS" "" "$Path"
        return @{ Success = $true; Message = "$itemCount dosya silindi"; Removed = $itemCount }
    } catch {
        Write-Log "Dosya silme hatası: $($_.Exception.Message)" "ERROR" "" $Path
        return @{ Success = $false; Message = $_.Exception.Message; Removed = 0 }
    }
}

# ====================== REGISTRY DEĞER YAZMA (SAFE) ======================
function Set-RegistrySafely {
    param(
        [string]$Path,
        [string]$Name,
        [object]$Value,
        [string]$Type = "DWord"
    )

    try {
        if (-not (Test-Path $Path)) {
            New-Item -Path $Path -Force -ErrorAction Stop | Out-Null
            Write-Log "Registry yolu oluşturuldu: $Path" "INFO" "" ""
        }

        Set-ItemProperty -Path $Path -Name $Name -Value $Value -Type $Type -Force -ErrorAction Stop
        Write-Log "Registry yazıldı: $Name=$Value" "SUCCESS" "" $Path
        return $true
    } catch {
        Write-Log "Registry yazma hatası: $($_.Exception.Message)" "ERROR" "" "$Path\$Name"
        return $false
    }
}

# ====================== SISTEM SNAPSHOT (BAŞLANGIÇ VE SONUÇ) ======================
$global:StartSnapshot = $null
$global:OperationCount = 0
$global:SuccessCount = 0
$global:ErrorCount = 0
$global:TaskFailed = $false

function Get-SystemSnapshot {
    <#
    .SYNOPSIS
    Sistemin şu anki durumunu alır (RAM, Disk).
    FreePhysicalMemory / TotalVisibleMemorySize KB cinsindendir.
    #>
    try {
        $osInfo = Get-CimInstance Win32_OperatingSystem -ErrorAction Stop
        $drive = Get-PSDrive C -ErrorAction SilentlyContinue

        # KB → GB dönüşümü
        $totalRamGB = [math]::Round($osInfo.TotalVisibleMemorySize / 1MB, 2)
        $freeRamGB = [math]::Round($osInfo.FreePhysicalMemory / 1MB, 2)
        $usedRamGB = [math]::Round($totalRamGB - $freeRamGB, 2)
        $usedPct = if ($totalRamGB -gt 0) {
            [math]::Round(($usedRamGB / $totalRamGB) * 100, 1)
        } else { 0 }

        $freeDiskGB = if ($drive) {
            [math]::Round($drive.Free / 1GB, 2)
        } else { 0 }

        return @{
            TotalRAM_GB      = $totalRamGB
            FreeRAM_GB       = $freeRamGB
            UsedRAM_GB       = $usedRamGB
            UsedRAM_Percent  = $usedPct
            FreeDiskSpace_GB = $freeDiskGB
            Timestamp        = Get-Date
        }
    } catch {
        Write-Log "Sistem snapshot hatası: $($_.Exception.Message)" "ERROR" "SystemMonitor"
        return @{
            TotalRAM_GB = 0
            FreeRAM_GB = 0
            UsedRAM_GB = 0
            UsedRAM_Percent = 0
            FreeDiskSpace_GB = 0
            Timestamp = Get-Date
        }
    }
}

function Start-SystemMonitoring {
    try {
        Start-Sleep -Milliseconds 800
        $global:StartSnapshot = Get-SystemSnapshot
        Write-Log "Sistem durumu kaydedildi" "INFO" "Monitor" "BoşRAM=$($global:StartSnapshot.FreeRAM_GB)GB, Kullanılan=%$($global:StartSnapshot.UsedRAM_Percent), Disk=$($global:StartSnapshot.FreeDiskSpace_GB)GB"
    } catch {
        Write-Log "Sistem izleme başlatılamadı: $($_.Exception.Message)" "ERROR" "Monitor"
    }
}

# ====================== HTML RAPOR FOOTER ======================
function Close-HtmlReport {
    try {
        $HtmlFooter = @"
    </table>

    <h2>📊 İşlem Özeti</h2>
    <div class="summary-box">
        <p>
            <span class="label">Toplam İşlem:</span> <span class="value">$($global:OperationCount)</span><br>
            <span class="label">Başarılı:</span> <span class="value" style="color: #00ff88;">$($global:SuccessCount)</span><br>
            <span class="label">Hata:</span> <span class="value" style="color: #ff6666;">$($global:ErrorCount)</span><br>
            <span class="label">Başarı Oranı:</span> <span class="value">
$( if ($global:OperationCount -gt 0) { [math]::Round(($global:SuccessCount / $global:OperationCount) * 100, 1) } else { 0 } )%
</span>
        </p>
    </div>

    <div class="footer">
        <p>
            🚀 <strong>Optemiz v$ScriptVersion</strong> | Sistem Bakım ve Optimizasyon Aracı<br>
            Geliştirici: Grok & Oğuz | <a href="https://github.com/ompekacar/Optemiz" style="color: #00ddff;">GitHub Repository</a><br>
            Rapor Tarihi: $(Get-Date -Format "dd MMMM yyyy HH:mm:ss")<br>
            <br>
            ℹ️ Bu araç personal ve ticari kullanım için ücretsizdir.<br>
            ⚠️ Tüm işlemler yönetici (Administrator) yetkisiyle yapılmıştır.
        </p>
    </div>

</body>
</html>
"@

        $HtmlFooter | Add-Content -Path $HtmlLogPath -Encoding UTF8 -Force
        Write-Log "HTML rapor kapatıldı ve tamamlandı" "SUCCESS" "HtmlReport"
    } catch {
        Write-Log "HTML rapor kapatma hatası: $($_.Exception.Message)" "ERROR" "HtmlReport"
    }
}

# ====================== BAŞLANGIÇ LOG ======================
Write-Log "Optemiz v$ScriptVersion başarıyla başlatıldı" "SUCCESS" "System" "Admin: $(Test-AdminRights)"
Write-Log "═════════════════════════════════════════" "INFO" "System" ""
