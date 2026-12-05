# =============================================
# Utils.ps1 - Optemiz v2.1.6
# Admin kontrol, error handling, merkezi menü
# =============================================

$LogFolder = "$PSScriptRoot\..\Logs"
$BackupRoot = "$PSScriptRoot\..\Backups"

if (-not (Test-Path $LogFolder)) { New-Item -Path $LogFolder -ItemType Directory -Force | Out-Null }
if (-not (Test-Path $BackupRoot)) { New-Item -Path $BackupRoot -ItemType Directory -Force | Out-Null }

$LogPath = "$LogFolder\optimization.log"
$HtmlLogPath = "$LogFolder\optimization.html"
$RunID = Get-Date -Format "yyyyMMdd_HHmmss"
$script:HtmlLogRows = New-Object 'System.Collections.Generic.List[string]'
$script:HtmlReportClosed = $false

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
    Start-Sleep -Seconds 3
    exit 1
}

function Save-HtmlReport {
    try {
        $lines = New-Object 'System.Collections.Generic.List[string]'
        $lines.Add('<!DOCTYPE html>')
        $lines.Add('<html lang="tr">')
        $lines.Add('<head>')
        $lines.Add('    <meta charset="UTF-8">')
        $lines.Add('    <meta name="viewport" content="width=device-width, initial-scale=1.0">')
        $lines.Add('    <title>Optemiz Bakım Raporu</title>')
        $lines.Add('    <style>')
        $lines.Add('        body { background: #111827; color: #e5e7eb; font-family: Consolas, monospace; margin: 20px; }')
        $lines.Add('        h1 { color: #00ff88; text-align: center; }')
        $lines.Add('        table { border-collapse: collapse; width: 100%; background: #1f2937; }')
        $lines.Add('        th, td { border: 1px solid #374151; padding: 8px; text-align: left; vertical-align: top; }')
        $lines.Add('        th { background: #374151; color: #ffffff; }')
        $lines.Add('        td.time { white-space: nowrap; width: 90px; }')
        $lines.Add('        td.level { width: 90px; font-weight: bold; }')
        $lines.Add('        td.module { width: 130px; }')
        $lines.Add('        tr.success td.level { color: #00ff88; }')
        $lines.Add('        tr.warning td.level { color: #fbbf24; }')
        $lines.Add('        tr.error td.level { color: #ff6666; }')
        $lines.Add('        tr.info td.level { color: #38bdf8; }')
        $lines.Add('        .summary-box { margin-top: 20px; padding: 12px; background: #1f2937; border: 1px solid #374151; }')
        $lines.Add('        .footer { margin-top: 20px; text-align: center; color: #9ca3af; }')
        $lines.Add('    </style>')
        $lines.Add('</head>')
        $lines.Add('<body>')
        $lines.Add('<h1>🚀 Optemiz Bakım Raporu</h1>')
        $lines.Add('<table>')
        $lines.Add('    <thead><tr><th>Saat</th><th>Seviye</th><th>Modül</th><th>Mesaj</th></tr></thead>')
        $lines.Add('    <tbody>')
        foreach ($row in $script:HtmlLogRows) { $lines.Add($row) }
        $lines.Add('    </tbody>')
        $lines.Add('</table>')

        if ($script:HtmlReportClosed) {
            $lines.Add('<h2>📊 İşlem Özeti</h2>')
            $lines.Add('<div class="summary-box">')
            $lines.Add("    <p>Toplam İşlem: $($global:OperationCount)<br>")
            $lines.Add("    Başarılı: <span style=""color: #00ff88;"">$($global:SuccessCount)</span><br>")
            $lines.Add("    Hata: <span style=""color: #ff6666;"">$($global:ErrorCount)</span></p>")
            $lines.Add('</div>')
            $version = if ($ScriptVersion) { $ScriptVersion } else { '2.1.6' }
            $lines.Add("<div class=""footer"">Optemiz v$version | $((Get-Date).ToString('dd MMMM yyyy HH:mm:ss'))</div>")
        }

        $lines.Add('</body>')
        $lines.Add('</html>')
        Set-Content -Path $HtmlLogPath -Value $lines.ToArray() -Encoding UTF8 -Force
    } catch {
        Write-Host "⚠️  HTML rapor yazma hatası: $($_.Exception.Message)" -ForegroundColor Yellow
    }
}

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
        $safeTime = [System.Security.SecurityElement]::Escape($Time)
        $safeLevel = [System.Security.SecurityElement]::Escape($Level)
        $safeModule = [System.Security.SecurityElement]::Escape($Module)
        $safeMessage = [System.Security.SecurityElement]::Escape($Message)
        if ($AdditionalInfo) {
            $safeMessage += ' | ' + [System.Security.SecurityElement]::Escape($AdditionalInfo)
        }
        $safeMessage = $safeMessage -replace "`r`n|`n|`r", '<br>'
        $script:HtmlLogRows.Add("<tr class='$Class'><td class='time'>$safeTime</td><td class='level'>$safeLevel</td><td class='module'>$safeModule</td><td>$safeMessage</td></tr>")
        Save-HtmlReport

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
        [Parameter(Mandatory = $true)] [string]$FilePath,
        [string[]]$Arguments = @(),
        [switch]$AllowNonZero
    )

    $output = & $FilePath @Arguments 2>&1
    $exitCode = if ($null -eq $LASTEXITCODE) { 0 } else { $LASTEXITCODE }

    if ($exitCode -ne 0 -and -not $AllowNonZero) {
        $details = ($output | Out-String).Trim()
        throw "$FilePath başarısız oldu. Çıkış kodu: $exitCode. $details"
    }

    return [pscustomobject]@{
        Output = ($output | Out-String).Trim()
        ExitCode = $exitCode
    }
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
            }
            Write-Log "Registry yedeği oluşturulamadı" "WARNING" $ModuleName
            return $null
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
    } catch { return $false }
}

# ====================== SISTEM SNAPSHOT ======================
$global:StartSnapshot = $null
$global:OperationCount = 0
$global:SuccessCount = 0
$global:ErrorCount = 0
$global:TaskFailed = $false

function Get-SystemSnapshot {
    try {
        $osInfo = Get-CimInstance Win32_OperatingSystem -ErrorAction Stop
        $drive = Get-PSDrive C -ErrorAction SilentlyContinue
        $totalRamGB = [math]::Round($osInfo.TotalVisibleMemorySize / 1MB, 2)
        $freeRamGB = [math]::Round($osInfo.FreePhysicalMemory / 1MB, 2)
        $usedRamGB = [math]::Round($totalRamGB - $freeRamGB, 2)
        $usedPct = if ($totalRamGB -gt 0) { [math]::Round(($usedRamGB / $totalRamGB) * 100, 1) } else { 0 }
        $freeDiskGB = if ($drive) { [math]::Round($drive.Free / 1GB, 2) } else { 0 }

        return @{ TotalRAM_GB=$totalRamGB; FreeRAM_GB=$freeRamGB; UsedRAM_GB=$usedRamGB; UsedRAM_Percent=$usedPct; FreeDiskSpace_GB=$freeDiskGB; Timestamp=Get-Date }
    } catch {
        Write-Log "Sistem snapshot hatası: $($_.Exception.Message)" "ERROR" "SystemMonitor"
        return @{ TotalRAM_GB=0; FreeRAM_GB=0; UsedRAM_GB=0; UsedRAM_Percent=0; FreeDiskSpace_GB=0; Timestamp=Get-Date }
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

function Close-HtmlReport {
    $script:HtmlReportClosed = $true
    Save-HtmlReport
}

function Reset-HtmlReport {
    $script:HtmlLogRows = New-Object 'System.Collections.Generic.List[string]'
    $script:HtmlReportClosed = $false
    Save-HtmlReport
}

function Open-HtmlReport {
    try {
        Save-HtmlReport
        Start-Process -FilePath $HtmlLogPath
    } catch {
        Write-Log "HTML rapor açılamadı: $($_.Exception.Message)" "ERROR" "System"
    }
}

Write-Log "Optemiz v$ScriptVersion başarıyla başlatıldı" "SUCCESS" "System" "Admin: $(Test-AdminRights)"
