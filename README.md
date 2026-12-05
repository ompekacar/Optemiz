![PowerShell](https://img.shields.io/badge/PowerShell-5.1+-blue)
![Windows](https://img.shields.io/badge/Windows-10%2F11-green)
![License](https://img.shields.io/badge/License-MIT-yellow)
[![Latest Release](https://img.shields.io/github/v/release/ompekacar/Optemiz?label=latest%20release)](https://github.com/ompekacar/Optemiz/releases/latest)

# 🚀 Optemiz v2.1.5

**Windows için güçlü, otomatik ve modern sistem bakım aracı**

Optemiz; Windows sistemini tarayan, temizleyen, optimize eden, gizlilik ayarlarını yöneten ve bakım sonuçlarını anlaşılır bir raporla sunan bir PowerShell aracıdır.

---

## ✨ Yeni ve İyileştirilmiş Özellikler

- **Ultra Otomatik Bakım:** Bakım işlemlerini tek tuşla çalıştırır.
- **Sistem Tarama ve Onarım:** SFC ve DISM kontrollerini yönetir.
- **Detaylı Bakım Raporu:** Öncesi ve sonrası RAM, disk ve CPU bilgilerini karşılaştırır.
- **Modern HTML Rapor:** Bakım işlemlerini tarayıcıda incelemek için HTML kayıt oluşturur.
- **Gelişmiş İşlem Sayacı:** Başarılı ve hatalı işlem sayısını doğru şekilde raporlar.
- **Güvenli Temizlik:** Kullanımda olan veya kilitli dosyaları atlar ve bakımın kalanına devam eder.
- **Güncelleme Kontrolü:** En son sürümü GitHub üzerinden kontrol eder.
- **Registry Yedekleme:** Belirli işlemler için registry yedeği oluşturabilir.
- **Ağ, performans, oyun ve gizlilik seçenekleri:** Windows ayarlarını kolayca düzenler.
- **BSOD Analizi ve Disk Kontrolleri:** Sistem sorunlarını incelemeye yardımcı olur.

---

## 🖥️ Gereksinimler

- Windows 10 veya Windows 11
- PowerShell 5.1 veya üzeri
- Yönetici (Administrator) yetkisi
- İnternet bağlantısı (güncelleme kontrolü ve bazı işlemler için)

---

## 🚀 Hızlı Kurulum

1. Depoyu indirip klasöre çıkarın.
2. `Start-Optemiz.bat` dosyasına sağ tıklayın.
3. **Yönetici olarak çalıştır** seçeneğini seçin.
4. Menüden **12** seçeneğini seçerek **Ultra Otomatik Bakım** başlatın.

> ⚠️ Optemiz sistem ayarlarını, dosyaları, ağ bağlantısını ve registry değerlerini değiştirebilir. Sisteminiz için gerekli yedekleri almadan çalıştırmayın.

---

## 📋 Ana Menü

| Seçenek | Açıklama |
|---:|---|
| 1 | Sistem taraması ve onarımı |
| 2 | Geçici dosya temizlikleri ve optimizasyon |
| 3 | Performans ayarları |
| 4 | Gizlilik ayarları |
| 5 | Ağ optimizasyonu |
| 6 | Oyun optimizasyonu |
| 7 | Driver taraması ve kontrolü |
| 8 | RAM tanılama |
| 9 | Disk kontrolü ve onarımı |
| 10 | BSOD analizi |
| 11 | Klasik tam bakım |
| 12 | Ultra otomatik bakım |
| 13 | HTML bakım raporunu aç |
| 14 | Son bakım raporunu göster |
| 15 | Güncelleme kontrolü |
| 0 | Çıkış |

---

## 📊 Rapor ve Log Dosyaları

Bakım işlemleri çalıştırıldığında raporlar aşağıdaki klasöre kaydedilir:

```text
Logs/optimization.log
Logs/optimization.html
```

Registry yedekleri varsayılan olarak şu klasörde tutulur:

```text
Backups/
```

---

## 📥 İndirme ve Güncelleme

- **[Optemiz v2.1.5 sürümünü indir](https://github.com/ompekacar/Optemiz/releases/tag/v2.1.5)**
- Menüde **15** seçeneğini kullanarak güncelleme kontrolü yapabilirsiniz.
- Yeni sürüm yayımlandığında indirme bağlantısı menüde gösterilir.

---

## ⚠️ Önemli Uyarılar

- Optemiz'i mutlaka **Yönetici olarak** çalıştırın.
- Ultra Otomatik Bakım; ağ, performans, registry ve gizlilik ayarlarını değiştirebilir.
- Kullanılmakta olan dosyalar temizlik sırasında atlanabilir.
- Önemli dosyalarınızı ve ayarlarınızı bakım öncesinde yedekleyin.
- İlk çalıştırmada `Logs` ve `Backups` klasörleri otomatik oluşturulur.
- İşletim sistemi dosyaları veya kritik servisler üzerinden hata oluşması halinde işlemi durdurup sonuçları kontrol edin.

---

## 🛠️ Geliştiriciler

- **Oğuz** ([@ompekacar](https://github.com/ompekacar))
- **Grok** (xAI) - Kod ve mimari destek

---

## 📄 Lisans

Bu proje **MIT Lisansı** ile kişisel ve ticari kullanım için ücretsiz olarak sunulmaktadır.

**Versiyon:** 2.1.5  
**Son Güncelleme:** 4 Aralık 2026

---

Öneri, hata bildirimi veya yeni özellik talebi için [GitHub Issues](https://github.com/ompekacar/Optemiz/issues) bölümünü kullanabilirsiniz.
