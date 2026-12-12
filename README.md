![PowerShell](https://img.shields.io/badge/PowerShell-5.1+-blue)
![Windows](https://img.shields.io/badge/Windows-10%2F11-green)
![License](https://img.shields.io/badge/License-MIT-yellow)
[![Latest Release](https://img.shields.io/github/v/release/ompekacar/Optemiz?label=latest%20release)](https://github.com/ompekacar/Optemiz/releases/latest)

# 🚀 Optemiz v2.1.6

**Windows için güçlü, otomatik ve modern sistem bakım aracı**

Optemiz; Windows sistemini tarayan, güvenli geçici dosyaları temizleyen, isteğe bağlı sistem ayarlarını yöneten ve sonuçları anlaşılır bir raporla sunan bir PowerShell aracıdır.

> ⚠️ **Uyarı:** Optemiz bazı Windows sistem ayarlarını değiştirebilir. İlk kullanımdan önce önemli verilerinizi yedeklemeniz önerilir. Onay isteyen işlemlerin açıklamalarını uygulamadan önce okuyun.

![Optemiz v2.1.6 ana menüsü](assets/optemiz-menu.png)

## 🆕 v2.1.6 yenilikleri

- Otomatik bakımda geçici dosya temizliği daha güvenli hale getirildi; kullanımda veya güvenli olmadığı belirlenen öğeler atlanır.
- Optemiz'in değiştirdiği kayıt defteri, güç planı ve hizmet ayarları yedeklenir ve ana menüdeki **16. seçenekle** geri alınabilir.
- SFC, DISM ve diğer bakım görevlerinin sonuçları daha doğru raporlanır; başarısızlıklar ve belirsiz sonuçlar başarı gibi gösterilmez.
- Ultra Otomatik Bakım, gizlilik, performans ve oyun ayarlarını kullanıcı onayı olmadan değiştirmez.

---

## ✨ Yeni ve İyileştirilmiş Özellikler

- **Ultra Otomatik Bakım:** Sistem taraması, güvenli geçici dosya temizliği, DNS önbelleği ve cihaz taramasını çalıştırır; performans ve gizlilik ayarlarını kendiliğinden değiştirmez.
- **Sistem Tarama ve Onarım:** SFC sonuç metnini ve DISM/CHKDSK çıkış kodlarını raporlar.
- **Detaylı Bakım Raporu:** Öncesi ve sonrası RAM, disk ve CPU bilgilerini karşılaştırır.
- **Modern HTML Rapor:** Bakım işlemlerini tarayıcıda incelemek için HTML kayıt oluşturur.
- **Doğru İşlem Durumu:** Başarılı, uyarılı ve başarısız görevleri ayrı raporlar.
- **Güvenli Temizlik:** Otomatik bakım yalnızca doğrulanmış geçici klasörleri temizler; Prefetch ve Windows Update dosyalarını otomatik silmez. Kullanıcı önbelleği ayrı onayla temizlenebilir.
- **Ayarları Geri Alma:** Optemiz'in değiştirdiği kayıt defteri, güç planı ve hizmet değerleri yedeklenir; ana menüdeki 16. seçenekle geri alınabilir.
- **Güncelleme Kontrolü:** En son sürümü GitHub üzerinden kontrol eder.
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

> ⚠️ Ultra bakım güvenli varsayılanlarla çalışır. Performans, gizlilik ve ağ ayarlarını değiştiren menü seçenekleri ayrıca onay ister; ağ yığını sıfırlaması otomatik olarak geri alınamaz.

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
| 16 | Son Optemiz ayar değişikliklerini geri al |
| 0 | Çıkış |

---

## 📊 Rapor ve Log Dosyaları

Bakım işlemleri çalıştırıldığında raporlar aşağıdaki klasöre kaydedilir:

```text
Logs/optimization.log
Logs/optimization.html
```

Optemiz ayarlarının geri alma kayıtları şu klasörde tutulur:

```text
Backups/Settings/
```

---

## 📥 İndirme ve Güncelleme

- **[Optemiz v2.1.6 sürümünü indir](https://github.com/ompekacar/Optemiz/releases/tag/v2.1.6)**
- Menüde **15** seçeneğini kullanarak güncelleme kontrolü yapabilirsiniz.
- Yeni sürüm yayımlandığında indirme bağlantısı menüde gösterilir.

---

## ⚠️ Önemli Uyarılar

- Optemiz'i mutlaka **Yönetici olarak** çalıştırın.
- Ultra Otomatik Bakım performans, gizlilik veya güç ayarlarını değiştirmez.
- Hizmet, güç planı ve gizlilik değişiklikleri kullanıcı seçimiyle uygulanır ve geri alma kaydı oluşturulur.
- Ağ yığını sıfırlaması özel ağ yapılandırmalarını etkileyebilir ve geri alma kaydı oluşturmaz.
- Başka bir uygulamanın kullandığı geçici dosyalar güvenlik için silinmez; raporda bilgilendirme olarak gösterilir ve bakım uyarısı sayılmaz.
- Ayarları geri almak için ana menüde **16** seçeneğini kullanın.
- İlk çalıştırmada `Logs` ve `Backups` klasörleri otomatik oluşturulur.
- İşletim sistemi dosyaları veya kritik servisler üzerinden hata oluşması halinde işlemi durdurup sonuçları kontrol edin.

---

## 🛠️ Geliştiriciler

1. Oğuz (@ompekacar) - Proje sahibi ve ana geliştirici
2. Grok (xAI) - Kod ve mimari destek
3. GitHub Copilot - Kod geliştirme, hata düzeltme ve dokümantasyon desteği
4. Microsoft Copilot - Analiz, hata ayıklama, PowerShell geliştirme ve dokümantasyon desteği

---

## 📄 Lisans

Bu proje **MIT Lisansı** ile kişisel ve ticari kullanım için ücretsiz olarak sunulmaktadır.

**Versiyon:** 2.1.6
**Son Güncelleme:** 12 Aralık 2026

---

Öneri, hata bildirimi veya yeni özellik talebi için [GitHub Issues](https://github.com/ompekacar/Optemiz/issues) bölümünü kullanabilirsiniz.
