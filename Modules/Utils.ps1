# =============================================
# Utils.ps1 - Optemiz v2.1.6
# Admin kontrol, error handling, merkezi menü
# =============================================

$LogFolder = "$PSScriptRoot\..\Logs"
$BackupRoot = "$PSScriptRoot\..\Backups"
$SettingsBackupRoot = Join-Path $BackupRoot "Settings"

if (-not (Test-Path $LogFolder)) { New-Item -Path $LogFolder -ItemType Directory -Force | Out-Null }
if (-not (Test-Path $BackupRoot)) { New-Item -Path $BackupRoot -ItemType Directory -Force | Out-Null }
if (-not (Test-Path $SettingsBackupRoot)) { New-Item -Path $SettingsBackupRoot -ItemType Directory -Force | Out-Null }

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
        $version = if ($ScriptVersion) { $ScriptVersion } else { '2.1.6' }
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
        $lines.Add("<div class=""summary-card""><span>Toplam log kaydı</span><strong>$($script:HtmlLogRows.Count)</strong></div>")
        $lines.Add("<div class=""summary-card success""><span>Başarılı kayıt</span><strong>$($script:HtmlLogCounts.success)</strong></div>")
        $lines.Add("<div class=""summary-card warning""><span>Uyarı kaydı</span><strong>$($script:HtmlLogCounts.warning)</strong></div>")
        $lines.Add("<div class=""summary-card error""><span>Hata kaydı</span><strong>$($script:HtmlLogCounts.error)</strong></div>")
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
            $lines.Add('<h2>📊 Bakım Görevleri Özeti</h2>')
            $lines.Add('<div class="summary-box">')
            $lines.Add("    <p>Toplam görev: $($global:OperationCount)<br>")
            $lines.Add("    Başarılı görev: <span style=""color: #00ff88;"">$($global:SuccessCount)</span><br>")
            $lines.Add("    Uyarılı görev: <span style=""color: #f5c451;"">$($global:WarningCount)</span><br>")
            $lines.Add("    Başarısız görev: <span style=""color: #ff6666;"">$($global:ErrorCount)</span></p>")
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

function Get-OptemizSfcOutcome {
    param(
        [Parameter(Mandatory = $true)][int]$ExitCode,
        [string]$Output = ""
    )

    if ($ExitCode -ne 0) {
        return [pscustomobject]@{ Level = "WARNING"; Message = "SFC başarısız oldu; çıkış kodu: $ExitCode" }
    }
    $normalizedOutput = [string]$Output -replace '[\x00-\x08\x0B\x0C\x0E-\x1F]', ''
    $normalizedOutput = $normalizedOutput -replace '\s+', ' '
    if ($normalizedOutput -match "(?i)(did\s+not\s+find\s+any\s+integrity\s+(violations|issues)|herhangi\s+bir\s+bütünlük\s+ihlali\s+bulmadı|bütünlük\s+ihlali\s+saptamadı)") {
        return [pscustomobject]@{ Level = "SUCCESS"; Message = "SFC tamamlandı; bütünlük ihlali bulunmadı" }
    }
    if ($normalizedOutput -match "(?i)(successfully\s+repaired|başarıyla\s+onardı|başarıyla\s+onarıldı)") {
        return [pscustomobject]@{ Level = "SUCCESS"; Message = "SFC tamamlandı; bozuk dosyalar onarıldı" }
    }
    if ($normalizedOutput -match "(?i)(unable\s+to\s+fix\s+some|could\s+not\s+repair|unable\s+to\s+repair|bazı.*onar(?:amadı|ılamadı)|onar(?:amadı|ılamadı).*bazı)") {
        return [pscustomobject]@{ Level = "WARNING"; Message = "SFC tamamlandı; bazı dosyalar onarılamadı" }
    }

    return [pscustomobject]@{ Level = "INFO"; Message = "SFC tamamlandı; sonuç metni doğrulanamadı, ayrıntıyı inceleyin" }
}
# ====================== SAFE CLEANUP ======================
function Test-OptemizFileInUseException {
    param([Parameter(Mandatory = $true)][System.Exception]$Exception)

    $currentException = $Exception
    while ($currentException) {
        if (($currentException.HResult -band 0xFFFF) -in @(32, 33) -or
            $currentException.Message -match "(?i)(being used by another process|used by another process|another process.*use|başka bir işlem.*kullan)") {
            return $true
        }
        $currentException = $currentException.InnerException
    }

    return $false
}

function Invoke-OptemizTempCleanup {
    $folders = @($env:TEMP)
    if ($env:SystemRoot) { $folders += (Join-Path $env:SystemRoot "Temp") }

    $removed = 0
    $skipped = New-Object 'System.Collections.Generic.List[string]'
    $inUse = New-Object 'System.Collections.Generic.List[string]'
    $visited = @{}

    foreach ($folder in $folders) {
        if ([string]::IsNullOrWhiteSpace($folder)) { continue }

        try {
            $fullPath = [System.IO.Path]::GetFullPath($folder)
            $rootPath = [System.IO.Path]::GetPathRoot($fullPath)
            $leaf = [System.IO.Path]::GetFileName($fullPath.TrimEnd('\'))
            if ($fullPath -eq $rootPath -or $leaf -ne "Temp") {
                $skipped.Add("$folder | Güvenli geçici klasör yolu olarak doğrulanamadı")
                continue
            }
            if ($visited.ContainsKey($fullPath)) { continue }
            $visited[$fullPath] = $true
            if (-not (Test-Path -LiteralPath $fullPath -PathType Container)) {
                $skipped.Add("$fullPath | Klasör bulunamadı")
                continue
            }
            $folderItem = Get-Item -LiteralPath $fullPath -Force -ErrorAction Stop
            if ($folderItem.Attributes -band [System.IO.FileAttributes]::ReparsePoint) {
                $skipped.Add("$fullPath | Bağlantı/junction olduğu için atlandı")
                continue
            }

            $items = Get-ChildItem -LiteralPath $fullPath -Force -ErrorAction Stop
            foreach ($item in $items) {
                if ($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) {
                    $skipped.Add("$($item.FullName) | Bağlantı/junction olduğu için atlandı")
                    continue
                }
                try {
                    Remove-Item -LiteralPath $item.FullName -Recurse -Force -ErrorAction Stop
                    $removed++
                } catch {
                    $detail = "$($item.FullName) | $($_.Exception.Message)"
                    if (Test-OptemizFileInUseException -Exception $_.Exception) {
                        $inUse.Add($detail)
                    } else {
                        $skipped.Add($detail)
                    }
                }
            }
        } catch {
            $skipped.Add("$folder | $($_.Exception.Message)")
        }
    }

    return [pscustomobject]@{
        RemovedCount = $removed
        SkippedCount = $skipped.Count + $inUse.Count
        SkippedItems = @($skipped) + @($inUse)
        OtherSkippedCount = $skipped.Count
        OtherSkippedItems = @($skipped)
        InUseCount = $inUse.Count
        InUseItems = @($inUse)
    }
}

# ====================== CHANGE JOURNAL AND RESTORE ======================
function Save-OptemizSettingsJournal {
    param([Parameter(Mandatory = $true)]$Journal)

    $Journal | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $script:SettingsJournalPath -Encoding UTF8 -Force
}

function Add-OptemizSettingsJournalEntry {
    param([Parameter(Mandatory = $true)][hashtable]$Entry)

    if (-not $script:CurrentSettingsJournal) {
        $script:CurrentSettingsJournal = [ordered]@{
            Version = 1
            CreatedAt = (Get-Date).ToString("o")
            Restored = $false
            Entries = @()
        }
        $script:SettingsJournalPath = Join-Path $SettingsBackupRoot ("settings-{0}-{1}.json" -f $RunID, $PID)
    }

    $entryKey = "{0}|{1}|{2}" -f $Entry.Type, $Entry.Path, $Entry.Name
    $exists = @($script:CurrentSettingsJournal.Entries | Where-Object {
        ("{0}|{1}|{2}" -f $_.Type, $_.Path, $_.Name) -eq $entryKey
    }).Count -gt 0

    if (-not $exists) {
        $script:CurrentSettingsJournal.Entries += $Entry
        Save-OptemizSettingsJournal -Journal $script:CurrentSettingsJournal
    }
}

function Register-OptemizRegistryChange {
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [Parameter(Mandatory = $true)][string]$Name
    )

    $entry = @{
        Type = "Registry"
        Path = $Path
        Name = $Name
        Exists = $false
        Value = $null
        ValueKind = $null
    }

    if (Test-Path -LiteralPath $Path) {
        $key = Get-Item -LiteralPath $Path -ErrorAction Stop
        if ($key.GetValueNames() -contains $Name) {
            $entry.Exists = $true
            $entry.Value = $key.GetValue($Name)
            $entry.ValueKind = $key.GetValueKind($Name).ToString()
        }
    }

    Add-OptemizSettingsJournalEntry -Entry $entry
}

function Set-OptemizRegistryDword {
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [Parameter(Mandatory = $true)][string]$Name,
        [Parameter(Mandatory = $true)][int]$Value
    )

    Register-OptemizRegistryChange -Path $Path -Name $Name
    if (-not (Test-Path -LiteralPath $Path)) {
        New-Item -Path $Path -Force -ErrorAction Stop | Out-Null
    }
    $key = Get-Item -LiteralPath $Path -ErrorAction Stop
    if ($key.GetValueNames() -contains $Name) {
        Set-ItemProperty -LiteralPath $Path -Name $Name -Value $Value -ErrorAction Stop
    } else {
        New-ItemProperty -LiteralPath $Path -Name $Name -Value $Value -PropertyType DWord -Force -ErrorAction Stop | Out-Null
    }
}

function Register-OptemizPowerPlanChange {
    $result = Invoke-NativeCommand -AllowNonZero -FilePath "powercfg.exe" -Arguments @("/getactivescheme")
    if ($result.ExitCode -ne 0) { throw "Etkin güç planı okunamadı. Kod: $($result.ExitCode)" }
    if ($result.Output -notmatch "(?i)([0-9a-f]{8}-(?:[0-9a-f]{4}-){3}[0-9a-f]{12})") {
        throw "Etkin güç planının kimliği çözümlenemedi."
    }

    Add-OptemizSettingsJournalEntry -Entry @{
        Type = "PowerPlan"
        Path = ""
        Name = "ActiveScheme"
        Value = $Matches[1]
    }
}

function Set-OptemizPowerPlan {
    param([Parameter(Mandatory = $true)][guid]$Scheme)

    Register-OptemizPowerPlanChange
    $result = Invoke-NativeCommand -AllowNonZero -FilePath "powercfg.exe" -Arguments @("/setactive", $Scheme.ToString())
    if ($result.ExitCode -ne 0) { throw "Güç planı etkinleştirilemedi. Kod: $($result.ExitCode). $($result.Output)" }
}

function Register-OptemizServiceChange {
    param([Parameter(Mandatory = $true)][string]$Name)

    $escapedName = $Name.Replace("'", "''")
    $service = Get-CimInstance -ClassName Win32_Service -Filter "Name='$escapedName'" -ErrorAction Stop
    if (-not $service) { throw "Hizmet bulunamadı: $Name" }
    Register-OptemizRegistryChange -Path "HKLM:\SYSTEM\CurrentControlSet\Services\$Name" -Name "DelayedAutoStart"

    Add-OptemizSettingsJournalEntry -Entry @{
        Type = "ServiceStartup"
        Path = ""
        Name = $Name
        Value = [string]$service.StartMode
    }
}

function Set-OptemizServiceStartup {
    param(
        [Parameter(Mandatory = $true)][string]$Name,
        [Parameter(Mandatory = $true)][ValidateSet("Automatic", "Manual", "Disabled")][string]$StartupType
    )

    Register-OptemizServiceChange -Name $Name
    Set-Service -Name $Name -StartupType $StartupType -ErrorAction Stop
}

function ConvertTo-OptemizRegistryValue {
    param([string]$Kind, $Value)

    switch ($Kind) {
        "DWord" { return [int]$Value }
        "QWord" { return [long]$Value }
        "String" { return [string]$Value }
        "ExpandString" { return [string]$Value }
        "MultiString" { return [string[]]$Value }
        "Binary" { return [byte[]]$Value }
        default { throw "Desteklenmeyen kayıt defteri türü: $Kind" }
    }
}

function Restore-OptemizChanges {
    $journalFile = Get-ChildItem -LiteralPath $SettingsBackupRoot -Filter "settings-*.json" -File -ErrorAction Stop |
        Sort-Object Name -Descending |
        Where-Object {
            try { -not (Get-Content -LiteralPath $_.FullName -Raw -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop).Restored }
            catch { $false }
        } |
        Select-Object -First 1

    if (-not $journalFile) {
        Write-Log "Geri alınacak Optemiz ayar yedeği bulunamadı" "INFO" "Restore"
        return $false
    }

    $journal = Get-Content -LiteralPath $journalFile.FullName -Raw -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop
    Write-Host "`nSon yedekteki $(@($journal.Entries).Count) ayar özgün değerlerine döndürülecek." -ForegroundColor Yellow
    $confirm = Read-Host "Devam etmek istiyor musunuz? (E/H)"
    if ($confirm -notmatch '^[Ee]$') {
        Write-Log "Ayarları geri alma kullanıcı tarafından iptal edildi" "INFO" "Restore"
        return $false
    }

    $restoreErrors = New-Object 'System.Collections.Generic.List[string]'
    $restoredCount = 0
    $restoreEntries = @($journal.Entries)
    [array]::Reverse($restoreEntries)

    foreach ($entry in $restoreEntries) {
        try {
            switch ($entry.Type) {
                "Registry" {
                    if ($entry.Exists) {
                        if (-not (Test-Path -LiteralPath $entry.Path)) {
                            New-Item -Path $entry.Path -Force -ErrorAction Stop | Out-Null
                        }
                        $key = Get-Item -LiteralPath $entry.Path -ErrorAction Stop
                        $value = ConvertTo-OptemizRegistryValue -Kind $entry.ValueKind -Value $entry.Value
                        if ($key.GetValueNames() -contains $entry.Name) {
                            Remove-ItemProperty -LiteralPath $entry.Path -Name $entry.Name -Force -ErrorAction Stop
                        }
                        New-ItemProperty -LiteralPath $entry.Path -Name $entry.Name -Value $value -PropertyType $entry.ValueKind -Force -ErrorAction Stop | Out-Null
                    } elseif (Test-Path -LiteralPath $entry.Path) {
                        $key = Get-Item -LiteralPath $entry.Path -ErrorAction Stop
                        if ($key.GetValueNames() -contains $entry.Name) {
                            Remove-ItemProperty -LiteralPath $entry.Path -Name $entry.Name -Force -ErrorAction Stop
                        }
                    }
                }
                "PowerPlan" {
                    $result = Invoke-NativeCommand -AllowNonZero -FilePath "powercfg.exe" -Arguments @("/setactive", [string]$entry.Value)
                    if ($result.ExitCode -ne 0) { throw "Güç planı geri yüklenemedi. Kod: $($result.ExitCode)" }
                }
                "ServiceStartup" {
                    $startupType = switch ([string]$entry.Value) {
                        "Auto" { "Automatic" }
                        "Manual" { "Manual" }
                        "Disabled" { "Disabled" }
                        default { throw "Desteklenmeyen başlangıç türü: $($entry.Value)" }
                    }
                    Set-Service -Name $entry.Name -StartupType $startupType -ErrorAction Stop
                }
                default { throw "Bilinmeyen yedek türü: $($entry.Type)" }
            }
            $restoredCount++
        } catch {
            $restoreErrors.Add("$($entry.Type) $($entry.Path) $($entry.Name): $($_.Exception.Message)")
        }
    }

    if ($restoreErrors.Count -gt 0) {
        Write-Log "Bazı ayarlar geri yüklenemedi ($($restoreErrors.Count))" "WARNING" "Restore" ($restoreErrors -join [Environment]::NewLine)
        return $false
    }

    $journal.Restored = $true
    $journal | Add-Member -MemberType NoteProperty -Name RestoredAt -Value (Get-Date).ToString("o") -Force
    $journal | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $journalFile.FullName -Encoding UTF8 -Force
    Write-Log "Önceki Optemiz ayarları geri yüklendi ($restoredCount kayıt)" "SUCCESS" "Restore" $journalFile.FullName
    return $true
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
$global:WarningCount = 0
$global:ErrorCount = 0
$global:TaskFailed = $false
$global:TaskWarning = $false

function Get-SystemSnapshot {
    try {
        $osInfo = Get-CimInstance Win32_OperatingSystem -ErrorAction Stop
        $systemDrive = [string]$osInfo.SystemDrive
        if ($systemDrive -notmatch '^[A-Za-z]:$') {
            $systemDrive = [System.IO.Path]::GetPathRoot([string]$osInfo.WindowsDirectory).TrimEnd('\')
        }
        $drive = Get-PSDrive -Name $systemDrive.TrimEnd(':') -ErrorAction SilentlyContinue
        $totalRamGB = [math]::Round($osInfo.TotalVisibleMemorySize / 1MB, 2)
        $freeRamGB = [math]::Round($osInfo.FreePhysicalMemory / 1MB, 2)
        $usedRamGB = [math]::Round($totalRamGB - $freeRamGB, 2)
        $usedPct = if ($totalRamGB -gt 0) { [math]::Round(($usedRamGB / $totalRamGB) * 100, 1) } else { 0 }
        $freeDiskGB = if ($drive) { [math]::Round($drive.Free / 1GB, 2) } else { $null }

        return @{ TotalRAM_GB=$totalRamGB; FreeRAM_GB=$freeRamGB; UsedRAM_GB=$usedRamGB; UsedRAM_Percent=$usedPct; FreeDiskSpace_GB=$freeDiskGB; SystemDrive=$systemDrive; Timestamp=Get-Date }
    } catch {
        Write-Log "Sistem snapshot hatası: $($_.Exception.Message)" "ERROR" "SystemMonitor"
        return @{ TotalRAM_GB=0; FreeRAM_GB=0; UsedRAM_GB=0; UsedRAM_Percent=0; FreeDiskSpace_GB=$null; SystemDrive=$null; Timestamp=Get-Date }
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
