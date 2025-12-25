# Issue Lifecycle Eklentisi - Kurulum ve Kullanım Kılavuzu

Bu doküman, Redmine Issue Lifecycle eklentisini nasıl kuracağınızı ve kullanacağınızı adım adım açıklar.

## Gereksinimler

- Redmine 4.0 veya üzeri
- Ruby 2.5 veya üzeri
- Redmine'in çalışır durumda olması
- Yönetici yetkileri (eklentiyi kurmak için)

## Kurulum Adımları

### 1. Eklentiyi Redmine'e Kopyalama

#### Windows'ta:
```powershell
# Redmine'in plugins dizinine eklentiyi kopyalayın
# Örnek: Redmine C:\redmine\ dizinindeyse
xcopy /E /I issue_lifecycle C:\redmine\plugins\issue_lifecycle
```

#### Linux/Mac'te:
```bash
# Redmine'in plugins dizinine eklentiyi kopyalayın
# Örnek: Redmine /var/www/redmine/ dizinindeyse
cp -r issue_lifecycle /var/www/redmine/plugins/
```

### 2. Redmine Dizinine Gitme

Terminal/PowerShell'de Redmine'in ana dizinine gidin:

```bash
# Windows PowerShell
cd C:\redmine

# Linux/Mac
cd /var/www/redmine
```

### 3. Veritabanı Migration'larını Çalıştırma

Eğer eklenti veritabanı tabloları oluşturuyorsa (bu eklentide yok, ancak gelecekte eklenebilir):

```bash
# Production ortamı için
rake redmine:plugins:migrate RAILS_ENV=production

# Development ortamı için
rake redmine:plugins:migrate RAILS_ENV=development
```

### 4. Redmine'i Yeniden Başlatma

#### Passenger kullanıyorsanız:
```bash
# touch tmp/restart.txt dosyası oluşturun
touch tmp/restart.txt
```

#### Unicorn/Thin/Puma kullanıyorsanız:
```bash
# Process'i yeniden başlatın
# Örnek Unicorn için:
kill -USR2 $(cat tmp/pids/unicorn.pid)
```

#### Windows Service olarak çalışıyorsa:
- Windows Services (services.msc) üzerinden Redmine servisini yeniden başlatın

#### Docker kullanıyorsanız:
```bash
docker-compose restart redmine
# veya
docker restart redmine-container
```

### 5. Eklentiyi Etkinleştirme

1. Redmine'e yönetici olarak giriş yapın
2. **Administration** (Yönetim) menüsüne gidin
3. **Plugins** (Eklentiler) sekmesine tıklayın
4. **Issue Lifecycle Tracker** eklentisinin listede göründüğünü kontrol edin

### 6. Projede Modülü Etkinleştirme

Her proje için modülü ayrı ayrı etkinleştirmeniz gerekir:

1. Bir projeye gidin
2. **Settings** (Ayarlar) sekmesine tıklayın
3. **Modules** (Modüller) sekmesine gidin
4. **Issue Lifecycle Tracker** modülünü işaretleyin
5. **Save** (Kaydet) butonuna tıklayın

## Kullanım

### Eklentiye Erişim

1. Modülü etkinleştirdiğiniz bir projeye gidin
2. Proje menüsünde (Overview, Issues, Wiki vs. linklerinin olduğu menü) **"İş Hayat Döngüsü"** linkini göreceksiniz
3. Bu linke tıklayarak eklenti sayfasına gidin

### Sayfa Özellikleri

#### Ana Tablo
- Tüm işlerin durum değişiklikleri listelenir
- İş numarası, konu, kategori, harcanan zaman, kullanıcı bilgileri gösterilir
- Tablo başlıklarına tıklayarak sıralama yapabilirsiniz

#### Filtreleme
- **Kategori filtresi**: Belirli bir kategoriye göre filtreleme
- **Kullanıcı filtresi**: Belirli bir kullanıcıya göre filtreleme
- **Uygula** butonu ile filtreleri aktif edin
- **Temizle** butonu ile filtreleri sıfırlayın

#### İş Detayları
- Her işin yanındaki **"İş Detayları"** butonuna tıklayın
- Sağ taraftan kayarak açılan panelde:
  - İşin durum zamanlarını gösteren pie chart
  - Detaylı durum zamanları tablosu

#### Grafikler
- Sayfanın alt kısmında iki grafik bulunur:
  - **Kategoriye Göre**: Bar chart ile kategorilerin zaman dağılımı
  - **Kullanıcıya Göre**: Pie chart ile kullanıcıların zaman dağılımı

## Sorun Giderme

### Menü Linki Görünmüyor

**Çözüm:**
1. Proje ayarlarından modülün etkinleştirildiğinden emin olun
2. Kullanıcının `view_issue_lifecycle` iznine sahip olduğundan emin olun
3. Redmine'i yeniden başlatın
4. Tarayıcı cache'ini temizleyin (Ctrl+F5)

### Grafikler Görünmüyor

**Çözüm:**
1. İnternet bağlantınızı kontrol edin (Chart.js CDN'den yüklenir)
2. Tarayıcı konsolunu açın (F12) ve hata mesajlarını kontrol edin
3. Firewall/CDN engellemesi olup olmadığını kontrol edin

### Veri Görünmüyor

**Çözüm:**
1. Projede iş kayıtları olduğundan emin olun
2. İşlerin durum değişikliği geçmişi olduğundan emin olun
3. Journal (günlük) kayıtlarının mevcut olduğunu kontrol edin

### 404 Hatası Alıyorum

**Çözüm:**
1. Modülün projede etkinleştirildiğinden emin olun
2. URL'nin doğru olduğundan emin olun: `/projects/:project_id/issue_lifecycle`
3. Redmine log dosyalarını kontrol edin: `log/production.log`

### Permission Denied Hatası

**Çözüm:**
1. Kullanıcının projeye erişim yetkisi olduğundan emin olun
2. Role'lerde `view_issue_lifecycle` izninin verildiğinden emin olun:
   - Administration → Roles and permissions
   - İlgili role'ü seçin
   - "View issue lifecycle" iznini işaretleyin

## Log Dosyalarını Kontrol Etme

Hata durumunda log dosyalarını kontrol edin:

```bash
# Production log
tail -f log/production.log

# Development log
tail -f log/development.log
```

## Eklentiyi Güncelleme

1. Yeni versiyonu plugins dizinine kopyalayın (eski dosyaların üzerine yazın)
2. Redmine'i yeniden başlatın
3. Gerekirse migration çalıştırın: `rake redmine:plugins:migrate RAILS_ENV=production`

## Eklentiyi Kaldırma

1. Proje ayarlarından modülü devre dışı bırakın
2. Eklenti dizinini silin: `rm -rf plugins/issue_lifecycle`
3. Redmine'i yeniden başlatın
4. (Opsiyonel) Migration'ları geri alın: `rake redmine:plugins:migrate NAME=issue_lifecycle VERSION=0 RAILS_ENV=production`

## Hızlı Başlangıç Checklist

- [ ] Eklentiyi `plugins/` dizinine kopyaladım
- [ ] Redmine'i yeniden başlattım
- [ ] Eklentinin Administration → Plugins'te göründüğünü kontrol ettim
- [ ] Bir projede modülü etkinleştirdim
- [ ] Proje menüsünde "İş Hayat Döngüsü" linkini görüyorum
- [ ] Sayfayı açtım ve veriler görünüyor

## Destek

Sorun yaşarsanız:
1. Log dosyalarını kontrol edin
2. Tarayıcı konsolundaki hataları kontrol edin
3. Redmine versiyonunuzun uyumlu olduğundan emin olun (4.0+)

## Notlar

- Eklenti proje bazlı çalışır, her proje için ayrı ayrı etkinleştirilmelidir
- Chart.js CDN üzerinden yüklenir, internet bağlantısı gereklidir
- Performans için büyük projelerde sayfalama eklenebilir (gelecek versiyon)




