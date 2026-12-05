# =============================================
# NetworkOptimization.ps1 - Ağ Optimizasyonu
# =============================================

Write-Log "Ağ Optimizasyonu modülü başladı" "INFO" "NetworkOptimization"

function Invoke-NetworkCommand {
    param([string]$Description, [scriptblock]$Command)
    try {
        & $Command
        Write-Log $Description "SUCCESS" "NetworkOptimization"
        return $true
    } catch {
        Write-Log "$Description hatası: $($_.Exception.Message)" "WARNING" "NetworkOptimization"
        return $false
    }
}

function Show-NetMenu {
    Clear-Host
    Write-Host "`n╔═══════════════════════════════════════════════════════════╗" -ForegroundColor Green
    Write-Host "║              🌐 AĞ OPTİMİZASYONU                          ║" -ForegroundColor Green
    Write-Host "╚═══════════════════════════════════════════════════════════╝" -ForegroundColor Green
    Write-Host ""
    Write-Host "   1. DNS Önbelleğini Temizle" -ForegroundColor Cyan
    Write-Host "   2. IP Yenile (Release/Renew)" -ForegroundColor Yellow
    Write-Host "   3. Ağ Adaptörlerini Sıfırla" -ForegroundColor Cyan
    Write-Host "   4. DNS Sunucularını Google Yap" -ForegroundColor Cyan
    Write-Host "   5. Ağ Durumunu Göster" -ForegroundColor Cyan
    Write-Host "   0. Ana Menüye Dön" -ForegroundColor Red
}

do {
    Show-NetMenu
    $netChoice = Read-Host "Seçiminiz"

    switch ($netChoice) {
        "1" {
            Invoke-NetworkCommand "DNS önbelleği temizleme" { $null = Invoke-NativeCommand -AllowNonZero -FilePath "ipconfig.exe" -Arguments @("/flushdns") } | Out-Null
        }
        "2" {
            Write-Host "⚠️  Bu işlem geçici olarak ağ bağlantısını kesebilir." -ForegroundColor Yellow
            $confirm = Read-Host "Devam etmek istiyor musunuz? (E/H)"
            if ($confirm -match '^[Ee]$') {
                Invoke-NetworkCommand "IP release" { $null = Invoke-NativeCommand -AllowNonZero -FilePath "ipconfig.exe" -Arguments @("/release") } | Out-Null
                Invoke-NetworkCommand "IP renew" { $null = Invoke-NativeCommand -AllowNonZero -FilePath "ipconfig.exe" -Arguments @("/renew") } | Out-Null
            }
        }
        "3" {
            Invoke-NetworkCommand "Ağ adaptörleri sıfırlama" {
                Backup-Registry -ModuleName "Network" | Out-Null
                $null = Invoke-NativeCommand -AllowNonZero -FilePath "netsh.exe" -Arguments @("winsock", "reset")
                $null = Invoke-NativeCommand -AllowNonZero -FilePath "netsh.exe" -Arguments @("int", "ip", "reset")
                Write-Host "Yeniden başlatma önerilir." -ForegroundColor Yellow
            } | Out-Null
        }
        "4" {
            Invoke-NetworkCommand "DNS ayarlarını Google olarak değiştirme" {
                foreach ($adapter in Get-NetAdapter -Physical -ErrorAction Stop | Where-Object Status -eq 'Up') {
                    $name = $adapter.Name
                    $null = Invoke-NativeCommand -AllowNonZero -FilePath "netsh.exe" -Arguments @("interface", "ip", "set", "dns", $name, "static", "8.8.8.8")
                    $null = Invoke-NativeCommand -AllowNonZero -FilePath "netsh.exe" -Arguments @("interface", "ip", "add", "dns", $name, "8.8.4.4", "index=2")
                }
            } | Out-Null
        }
        "5" {
            try {
                Get-NetAdapter -ErrorAction Stop | Select-Object Name, Status, LinkSpeed, MacAddress | Format-Table -AutoSize
                Write-Log "Ağ durumu görüntülendi" "SUCCESS" "NetworkOptimization"
            } catch {
                Write-Log "Ağ sorgusu hatası: $($_.Exception.Message)" "WARNING" "NetworkOptimization"
            }
        }
        "0" { break }
        default { Write-Host "❌ Geçersiz seçim!" -ForegroundColor Red }
    }

    if ($netChoice -ne "0") { Read-Host "`nDevam etmek için Enter tuşuna basın..." }
} while ($netChoice -ne "0")

Clear-Host
Write-Log "NetworkOptimization modülü kapatıldı" "SUCCESS" "NetworkOptimization"
