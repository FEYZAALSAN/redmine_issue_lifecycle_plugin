# Windows'ta Redmine Eklentisi Kurulumu

Bu kılavuz Windows işletim sisteminde Redmine eklentisini kurmak için özel adımları içerir.

## Hızlı Başlangıç (Windows)

### 1. Redmine Dizininizi Bulun

Redmine'inizin kurulu olduğu dizini bulun. Genellikle şu konumlarda olabilir:
- `C:\redmine\`
- `C:\xampp\htdocs\redmine\`
- `C:\wamp\www\redmine\`
- `C:\Bitnami\redmine\`

### 2. PowerShell veya Komut İstemi'ni Açın

**PowerShell'i Yönetici Olarak Açma:**
1. Windows tuşuna basın
2. "PowerShell" yazın
3. Sağ tıklayın ve "Yönetici olarak çalıştır" seçin

### 3. Eklentiyi Kopyalama

PowerShell'de şu komutları çalıştırın:

```powershell
# Redmine dizinine gidin (örnek)
cd C:\redmine

# Eklentiyi plugins dizinine kopyalayın
# Eğer issue_lifecycle klasörü başka bir yerdeyse, tam yolunu belirtin
Copy-Item -Path "C:\ozgur_proje\issue_lifecycle" -Destination "C:\redmine\plugins\issue_lifecycle" -Recurse
```

**Alternatif Yöntem (Dosya Gezgini ile):**
1. `C:\ozgur_proje\issue_lifecycle` klasörünü açın
2. Tüm dosyaları seçin (Ctrl+A)
3. Kopyalayın (Ctrl+C)
4. `C:\redmine\plugins\` dizinine gidin
5. Yeni klasör oluşturun: `issue_lifecycle`
6. İçine yapıştırın (Ctrl+V)

### 4. Redmine'i Yeniden Başlatma

#### Bitnami Stack Kullanıyorsanız:
```powershell
# Bitnami Control Panel'i açın
# Redmine servisini durdurun ve başlatın
```

#### XAMPP Kullanıyorsanız:
1. XAMPP Control Panel'i açın
2. Apache'yi durdurun
3. Apache'yi tekrar başlatın

#### Passenger/Standalone Redmine:
```powershell
cd C:\redmine
# restart.txt dosyası oluşturun
New-Item -Path "tmp\restart.txt" -ItemType File -Force
```

#### Windows Service Olarak:
1. Windows tuşu + R
2. `services.msc` yazın ve Enter'a basın
3. "Redmine" servisini bulun
4. Sağ tıklayın → "Yeniden Başlat"

### 5. Redmine Web Arayüzünden Kontrol

1. Tarayıcınızda Redmine'i açın: `http://localhost:3000` (veya kurulumunuza göre)
2. Yönetici olarak giriş yapın
3. **Administration** (Yönetim) → **Plugins** (Eklentiler) menüsüne gidin
4. **Issue Lifecycle Tracker** eklentisinin listede göründüğünü kontrol edin

### 6. Projede Modülü Etkinleştirme

1. Herhangi bir projeye gidin
2. **Settings** (Ayarlar) → **Modules** (Modüller) sekmesine tıklayın
3. **Issue Lifecycle Tracker** modülünü işaretleyin
4. **Save** (Kaydet) butonuna tıklayın

### 7. Eklentiyi Kullanma

1. Proje menüsünde **"İş Hayat Döngüsü"** linkini göreceksiniz
2. Linke tıklayarak eklenti sayfasına gidin

## Sorun Giderme (Windows)

### "Permission Denied" Hatası

**Çözüm:**
```powershell
# PowerShell'i Yönetici olarak çalıştırın
# Dosya izinlerini kontrol edin
Get-Acl C:\redmine\plugins\issue_lifecycle
```

### Eklenti Görünmüyor

**Kontrol Listesi:**
1. ✅ Eklenti `plugins\issue_lifecycle` dizininde mi?
2. ✅ `init.rb` dosyası var mı?
3. ✅ Redmine yeniden başlatıldı mı?
4. ✅ Log dosyalarında hata var mı?

**Log Kontrolü:**
```powershell
cd C:\redmine
Get-Content log\production.log -Tail 50
```

### Grafikler Görünmüyor

1. İnternet bağlantınızı kontrol edin
2. Tarayıcı konsolunu açın (F12)
3. Network sekmesinde Chart.js yüklenip yüklenmediğini kontrol edin

### PowerShell Komutları

```powershell
# Redmine dizinine git
cd C:\redmine

# Eklenti dizinini kontrol et
Test-Path plugins\issue_lifecycle

# Eklenti dosyalarını listele
Get-ChildItem plugins\issue_lifecycle -Recurse

# Log dosyasını oku
Get-Content log\production.log -Tail 100

# Redmine'i yeniden başlat (restart.txt oluştur)
New-Item -Path "tmp\restart.txt" -ItemType File -Force
```

## Dosya Yapısı Kontrolü

Eklentinin doğru kurulduğunu kontrol etmek için:

```powershell
# Tüm dosyaların varlığını kontrol edin
Test-Path plugins\issue_lifecycle\init.rb
Test-Path plugins\issue_lifecycle\app\controllers\issue_lifecycle_controller.rb
Test-Path plugins\issue_lifecycle\app\views\issue_lifecycle\index.html.erb
Test-Path plugins\issue_lifecycle\assets\stylesheets\issue_lifecycle.css
Test-Path plugins\issue_lifecycle\assets\javascripts\issue_lifecycle.js
```

Hepsi `True` döndürmelidir.

## Hızlı Test

Eklentinin çalışıp çalışmadığını test etmek için:

1. Redmine'e giriş yapın
2. Bir projeye gidin
3. Proje ayarlarından modülü etkinleştirin
4. Proje menüsünde "İş Hayat Döngüsü" linkini arayın
5. Linke tıklayın ve sayfanın açıldığını kontrol edin

## Notlar

- Windows'ta dosya yolları ters eğik çizgi (`\`) kullanır
- PowerShell'de komutlar büyük/küçük harf duyarlı değildir
- Yönetici yetkileri gerekebilir
- Antivirus yazılımı dosya kopyalamayı engelleyebilir

## Yardım

Sorun yaşarsanız:
1. Log dosyalarını kontrol edin: `C:\redmine\log\production.log`
2. Tarayıcı konsolunu açın (F12) ve hataları kontrol edin
3. Redmine versiyonunuzu kontrol edin (4.0+ gerekli)




