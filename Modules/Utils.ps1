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
$script:HtmlLogRows = New-Object 'System.Collections.Generic.List[string]'
$script:HtmlLogCounts = @{ success = 0; warning = 0; error = 0; info = 0 }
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
        $version = if ($ScriptVersion) { $ScriptVersion } else { '2.1.5' }
        $lines.Add('<!DOCTYPE html>')
        $lines.Add('<html lang="tr">')
        $lines.Add('<head>')
        $lines.Add('    <meta charset="UTF-8">')
        $lines.Add('    <meta name="viewport" content="width=device-width, initial-scale=1.0">')
        $lines.Add('    <title>Optemiz Bakım Raporu</title>')
        $lines.Add('    <style>')
        $lines.Add('        :root { color-scheme: dark; --bg: #0b1220; --panel: #111c2e; --border: #26364d; --text: #e5edf7; --muted: #9aabc0; --green: #42d392; --yellow: #f5c451; --red: #ff7777; --blue: #70b7ff; }')
        $lines.Add('        * { box-sizing: border-box; }')
        $lines.Add('        body { max-width: 1440px; margin: 0 auto; padding: 28px; background: var(--bg); color: var(--text); font: 15px/1.5 "Segoe UI", Arial, sans-serif; }')
        $lines.Add('        h1 { margin: 0; font-size: 28px; }')
        $lines.Add('        .subtitle, .muted { color: var(--muted); }')
        $lines.Add('        .summary-cards { display: grid; grid-template-columns: repeat(auto-fit, minmax(145px, 1fr)); gap: 12px; margin: 22px 0; }')
        $lines.Add('        .summary-card, .filters, .summary-box { padding: 14px 16px; background: var(--panel); border: 1px solid var(--border); border-radius: 10px; }')
        $lines.Add('        .summary-card span { display: block; color: var(--muted); font-size: 13px; }')
        $lines.Add('        .summary-card strong { display: block; margin-top: 4px; font-size: 24px; }')
        $lines.Add('        .summary-card.error strong { color: var(--red); } .summary-card.warning strong { color: var(--yellow); } .summary-card.success strong { color: var(--green); }')
        $lines.Add('        .filters { display: flex; flex-wrap: wrap; align-items: end; gap: 14px; margin-bottom: 8px; }')
        $lines.Add('        .filters label { display: grid; gap: 5px; color: var(--muted); font-size: 13px; }')
        $lines.Add('        input, select { min-height: 38px; padding: 7px 10px; color: var(--text); background: #0b1220; border: 1px solid var(--border); border-radius: 6px; font: inherit; }')
        $lines.Add('        #log-search { width: min(440px, 72vw); }')
        $lines.Add('        .filter-status { min-height: 22px; color: var(--muted); font-size: 13px; }')
        $lines.Add('        .table-wrap { overflow-x: auto; border: 1px solid var(--border); border-radius: 10px; }')
        $lines.Add('        table { width: 100%; border-collapse: collapse; background: var(--panel); }')
        $lines.Add('        th, td { padding: 11px 13px; border-bottom: 1px solid var(--border); text-align: left; vertical-align: top; }')
        $lines.Add('        th { position: sticky; top: 0; z-index: 1; background: #1a2a40; color: #dce8f6; font-size: 12px; text-transform: uppercase; letter-spacing: .04em; }')
        $lines.Add('        tr:last-child td { border-bottom: 0; } tr:hover { background: #16243a; }')
        $lines.Add('        [hidden] { display: none !important; }')
        $lines.Add('        td.time { min-width: 86px; white-space: nowrap; color: var(--muted); font-variant-numeric: tabular-nums; }')
        $lines.Add('        td.level { min-width: 94px; font-weight: 700; } td.module { min-width: 125px; color: #bdcce0; }')
        $lines.Add('        tr.success td.level { color: var(--green); } tr.warning td.level { color: var(--yellow); } tr.error td.level { color: var(--red); } tr.info td.level { color: var(--blue); }')
        $lines.Add('        .log-details { margin-top: 7px; color: var(--muted); font-size: 13px; }')
        $lines.Add('        .log-details summary { width: fit-content; color: var(--blue); cursor: pointer; }')
        $lines.Add('        .log-details pre { max-height: 320px; overflow: auto; margin: 8px 0 0; padding: 10px; background: #0b1220; border: 1px solid var(--border); border-radius: 6px; color: var(--text); font: 12px/1.5 Consolas, monospace; white-space: pre-wrap; overflow-wrap: anywhere; }')
        $lines.Add('        .summary-box { margin-top: 22px; } .footer { margin-top: 20px; text-align: center; color: var(--muted); font-size: 13px; }')
        $lines.Add('        @media (max-width: 640px) { body { padding: 16px; } h1 { font-size: 22px; } th, td { padding: 9px; } }')
        $lines.Add('    </style>')
        $lines.Add('</head>')
        $lines.Add('<body>')
        $lines.Add('<header><h1>🚀 Optemiz Bakım Raporu</h1>')
        $lines.Add("<p class=""subtitle"">v$version · Oluşturulma: $((Get-Date).ToString('dd MMMM yyyy HH:mm:ss'))</p></header>")
        $lines.Add('<section class="summary-cards" aria-label="Kayıt özeti">')
        $lines.Add("<div class=""summary-card""><span>Toplam kayıt</span><strong>$($script:HtmlLogRows.Count)</strong></div>")
        $lines.Add("<div class=""summary-card success""><span>Başarılı</span><strong>$($script:HtmlLogCounts.success)</strong></div>")
        $lines.Add("<div class=""summary-card warning""><span>Uyarı</span><strong>$($script:HtmlLogCounts.warning)</strong></div>")
        $lines.Add("<div class=""summary-card error""><span>Hata</span><strong>$($script:HtmlLogCounts.error)</strong></div>")
        $lines.Add('</section>')
        $lines.Add('<section class="filters" aria-label="Kayıt filtreleri">')
        $lines.Add('<label for="log-search">Kayıtlarda ara<input id="log-search" type="search" placeholder="Mesaj veya modül adı"></label>')
        $lines.Add('<label for="level-filter">Seviyeye göre filtrele<select id="level-filter"><option value="all">Tüm kayıtlar</option><option value="error">Hatalar</option><option value="warning">Uyarılar</option><option value="success">Başarılı</option><option value="info">Bilgi</option></select></label>')
        $lines.Add('</section>')
        $lines.Add('<p id="filter-status" class="filter-status" aria-live="polite"></p>')
        $lines.Add('<div class="table-wrap"><table id="log-table">')
        $lines.Add('    <thead><tr><th>Saat</th><th>Seviye</th><th>Modül</th><th>Mesaj / Detay</th></tr></thead>')
        $lines.Add('    <tbody id="log-rows">')
        foreach ($row in $script:HtmlLogRows) { $lines.Add($row) }
        $lines.Add('    </tbody>')
        $lines.Add('</table></div>')

        if ($script:HtmlReportClosed) {
            $lines.Add('<h2>📊 İşlem Özeti</h2>')
            $lines.Add('<div class="summary-box">')
            $lines.Add("    <p>Toplam İşlem: $($global:OperationCount)<br>")
            $lines.Add("    Başarılı: <span style=""color: #00ff88;"">$($global:SuccessCount)</span><br>")
            $lines.Add("    Hata: <span style=""color: #ff6666;"">$($global:ErrorCount)</span></p>")
            $lines.Add('</div>')
        }

        $lines.Add("<div class=""footer"">Optemiz v$version · Rapor tarihi: $((Get-Date).ToString('dd MMMM yyyy HH:mm:ss'))</div>")
        $lines.Add('<script>')
        $lines.Add('const rows = Array.from(document.querySelectorAll("#log-rows tr"));')
        $lines.Add('const search = document.getElementById("log-search");')
        $lines.Add('const level = document.getElementById("level-filter");')
        $lines.Add('const status = document.getElementById("filter-status");')
        $lines.Add('function filterLogs() {')
        $lines.Add('  const query = search.value.trim().toLowerCase();')
        $lines.Add('  let visible = 0;')
        $lines.Add('  rows.forEach(row => {')
        $lines.Add('    const matchesText = row.textContent.toLowerCase().includes(query);')
        $lines.Add('    const matchesLevel = level.value === "all" || row.classList.contains(level.value);')
        $lines.Add('    row.hidden = !(matchesText && matchesLevel);')
        $lines.Add('    if (!row.hidden) visible++;')
        $lines.Add('  });')
        $lines.Add('  status.textContent = "Gösterilen " + visible + " / " + rows.length + " kayıt";')
        $lines.Add('}')
        $lines.Add('search.addEventListener("input", filterLogs);')
        $lines.Add('level.addEventListener("change", filterLogs);')
        $lines.Add('filterLogs();')
        $lines.Add('</script>')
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
        $script:HtmlLogCounts[$Class]++
        $safeTime = [System.Security.SecurityElement]::Escape($Time)
        $safeLevel = [System.Security.SecurityElement]::Escape($Level)
        $safeModule = [System.Security.SecurityElement]::Escape($Module)
        $safeMessage = [System.Security.SecurityElement]::Escape($Message)
        $safeMessage = $safeMessage -replace "`r`n|`n|`r", '<br>'
        if ($AdditionalInfo) {
            $safeAdditionalInfo = [System.Security.SecurityElement]::Escape($AdditionalInfo)
            $script:HtmlLogRows.Add("<tr class='$Class'><td class='time'>$safeTime</td><td class='level'>$safeLevel</td><td class='module'>$safeModule</td><td>$safeMessage<details class='log-details'><summary>Ek ayrıntıyı göster</summary><pre>$safeAdditionalInfo</pre></details></td></tr>")
        } else {
            $script:HtmlLogRows.Add("<tr class='$Class'><td class='time'>$safeTime</td><td class='level'>$safeLevel</td><td class='module'>$safeModule</td><td>$safeMessage</td></tr>")
        }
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
    $script:HtmlLogCounts = @{ success = 0; warning = 0; error = 0; info = 0 }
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
