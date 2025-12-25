# Visual Studio Code'da Projeyi Açma - Hızlı Başlangıç

## 🚀 3 Adımda Açma

### Yöntem 1: VS Code'dan Doğrudan Açma (Önerilen)

1. **Visual Studio Code'u açın**
   - Windows'ta: Başlat menüsünden "Visual Studio Code" arayın

2. **Dosya menüsünden açın**
   - `File` → `Open Folder` (veya `Ctrl+K Ctrl+O`)
   - Klasör seçin: `C:\ozgur_proje\issue_lifecycle`
   - "Select Folder" butonuna tıklayın

3. **Hazır!** Proje açıldı

### Yöntem 2: Dosya Gezgini'nden Açma

1. **Windows Explorer'ı açın**
   - `C:\ozgur_proje\issue_lifecycle` klasörüne gidin

2. **Klasöre sağ tıklayın**
   - "Open with Code" seçeneğini seçin
   - Eğer bu seçenek yoksa, önce VS Code'u kurun

3. **Hazır!** Proje açıldı

### Yöntem 3: PowerShell/CMD'den Açma

1. **PowerShell veya CMD'yi açın**

2. **Şu komutları çalıştırın:**
```powershell
cd C:\ozgur_proje\issue_lifecycle
code .
```

3. **Hazır!** Proje açıldı

## 📦 Gerekli Eklentileri Yükleme

VS Code açıldıktan sonra önerilen eklentiler otomatik önerilir:

1. **VS Code sağ alt köşede bildirim gösterir**
   - "This workspace has extension recommendations" mesajı
   - "Install All" butonuna tıklayın

2. **Manuel yükleme:**
   - `Ctrl+Shift+X` tuşlarına basın (Extensions)
   - Şu eklentileri arayıp yükleyin:
     - **Ruby** (rebornix.ruby)
     - **Ruby LSP** (Shopify.ruby-lsp)
     - **ERB Beautify** (aliariff.vscode-erb-beautify)

## ✅ Kontrol Listesi

Projeyi açtıktan sonra şunları kontrol edin:

- [ ] Sol panelde dosya ağacı görünüyor mu?
- [ ] `app/controllers/issue_lifecycle_controller.rb` dosyası görünüyor mu?
- [ ] Ruby dosyaları renklendirilmiş mi? (syntax highlighting)
- [ ] Sağ alt köşede "Ruby" yazıyor mu? (dil modu)

## 🎨 VS Code Özelliklerini Kullanma

### Dosya Arama
- `Ctrl+P` → Hızlı dosya arama
- Örnek: `controller` yazın → Controller dosyasını bulur

### Kodda Arama
- `Ctrl+Shift+F` → Tüm projede arama
- Örnek: `calculate_issue_status_times` arayın

### Terminal
- `Ctrl+` ` (backtick) → Terminal aç/kapat
- PowerShell komutlarını çalıştırabilirsiniz

### Kod Formatlama
- `Shift+Alt+F` → Tüm dosyayı formatla
- Sağ tık → "Format Document"

## 🔍 Proje Yapısını İnceleme

Açtığınızda şu yapıyı göreceksiniz:

```
issue_lifecycle/
├── app/
│   ├── controllers/
│   │   └── issue_lifecycle_controller.rb  ← Ana controller
│   └── views/
│       └── issue_lifecycle/
│           └── index.html.erb           ← Ana sayfa
├── assets/
│   ├── stylesheets/
│   │   └── issue_lifecycle.css          ← Stiller
│   └── javascripts/
│       └── issue_lifecycle.js           ← JavaScript
└── init.rb                               ← Eklenti ana dosyası
```

## 💡 İpuçları

### Syntax Highlighting Çalışmıyorsa
1. Sağ alt köşede dil modunu kontrol edin
2. "Select Language Mode" ile "Ruby" seçin

### IntelliSense Çalışmıyorsa
1. Ruby LSP eklentisinin yüklü olduğundan emin olun
2. `Ctrl+Shift+P` → "Ruby: Restart Language Server"

### Hızlı Navigasyon
- `Ctrl+Click` → Tanıma git
- `F12` → Tanıma git
- `Alt+Left/Right` → Geri/İleri

## 🎯 Sonraki Adımlar

1. ✅ Projeyi VS Code'da açtınız
2. ✅ Eklentileri yüklediniz
3. 📝 Kodları inceleyebilirsiniz
4. ✏️ Kodları düzenleyebilirsiniz
5. 🔍 Dosyaları arayabilirsiniz

## ❓ Sorun mu Yaşıyorsunuz?

### VS Code Açılmıyor
- VS Code'un kurulu olduğundan emin olun
- [code.visualstudio.com](https://code.visualstudio.com) adresinden indirin

### "code" Komutu Çalışmıyor
- VS Code'u kurarken "Add to PATH" seçeneğini işaretleyin
- Veya VS Code'u manuel olarak açın

### Dosyalar Görünmüyor
- Doğru klasörü açtığınızdan emin olun: `C:\ozgur_proje\issue_lifecycle`
- Sol panelde "Explorer" ikonuna tıklayın (üstteki klasör ikonu)

## 🎉 Başarılı!

Artık projeyi VS Code'da açtınız ve kodları inceleyebilir, düzenleyebilirsiniz!

