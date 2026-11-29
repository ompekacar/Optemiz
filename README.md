![PowerShell](https://img.shields.io/badge/PowerShell-5.1+-blue)
![Windows](https://img.shields.io/badge/Windows-10%2F11-green)
![License](https://img.shields.io/badge/License-MIT-yellow)
[![Latest Release](https://img.shields.io/badge/Latest-v2.1.4-brightgreen)](https://github.com/ompekacar/Optemiz/releases/tag/v2.1.4)

# 🚀 Optemiz v2.1.4

**Windows için Tam Otomatik Sistem Bakım ve Optimizasyon Aracı**

Optemiz, bilgisayarınızı tek tıkla temizleyen, hızlandıran, gizliliğini koruyan ve performansını artıran güçlü bir PowerShell aracıdır.

---

## 🆕 v2.1.4 Yenilikleri

- **RAM ölçümü düzeltildi:** Toplam, boş ve kullanılan RAM oranı birlikte gösterilir.
- **Boş RAM notu iyileştirildi:** Bakım sonrası Windows önbelleği nedeniyle boş RAM azalırsa açıklayıcı bilgilendirme yapılır.
- **CPU ölçümü düzeltildi:** `Get-Counter` kullanılır; başarısız olursa WMI üzerinden otomatik yedekleme yapılır.
- **Daha stabil snapshot:** Ölçüm öncesinde kısa bekleme süresi eklenmiştir.
- Ultra Otomatik Bakım ve HTML rapor sistemi korunmuştur.
- Windows 11 26H2 üzerinde test edilmiştir.

---

## 🛠️ Ana Özellikler

- **Ultra Otomatik Bakım:** Hiç soru sormadan kapsamlı bakım yapar
- **Detaylı Öncesi–Sonrası Raporu:** RAM, disk ve CPU iyileşmesini gösterir
- **Modern HTML Log Raporu:** Tarayıcıda kolayca görüntülenir
- **Registry Yedekleme Sistemi:** Güvenli değişiklikler için yedek oluşturur
- **Driver Güncelleme Kontrolü**
- **Kapsamlı Gizlilik Ayarları**
- **Oyun Optimizasyonu:** Game Mode ve yüksek performans ayarları
- **BSOD Analizi**

---

## 🚀 Kurulum

1. `Start-Optemiz.bat` dosyasına **sağ tıkla → Yönetici olarak çalıştır**.
2. Meniden **12** numarasını seçerek **Ultra Otomatik Bakım** başlatabilirsin.

### Diğer Kullanışlı Seçenekler

- **6:** Oyun optimizasyonu
- **10:** BSOD sorunlarını inceleme
- **14:** Son bakım raporunu görüntüleme
- **15:** Güncelleme kontrolü

---

## 📥 İndirme

- **[En son sürüm: v2.1.4](https://github.com/ompekacar/Optemiz/releases/tag/v2.1.4)**
- Program içinden **15 – Güncelleme Kontrolü** seçeneğiyle otomatik olarak kontrol edebilirsin.

---

## 👨‍💻 Geliştiriciler

- **Oğuz** (@ompekacar)
- **Grok** (xAI) - Kod ve mimari destek

---

## ⚠️ Önemli Uyarılar

- Script **mutlaka Yönetici (Administrator)** olarak çalıştırılmalıdır.
- İlk çalıştırmada `Logs` ve `Backups` klasörleri otomatik oluşturulur.
- Registry yedekleri `Backups` klasörüne alınır.

---

## 📜 Lisans

Bu proje kişisel ve ticari kullanım için ücretsiz olarak MIT lisansı ile dağıtılmaktadır.

**Son Güncelleme:** Kasım 2026  
**Versiyon:** 2.1.4

---

Herhangi bir öneri, hata bildirimi veya yeni özellik talebiniz için [Issues](https://github.com/ompekacar/Optemiz/issues) bölümünü kullanabilirsiniz.
