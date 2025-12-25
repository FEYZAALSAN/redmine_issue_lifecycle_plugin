# Visual Studio Code ile Projeyi Açma

Bu kılavuz, Redmine Issue Lifecycle eklentisini Visual Studio Code'da nasıl açacağınızı ve düzenleyeceğinizi gösterir.

## Visual Studio Code Kurulumu

### 1. VS Code'u İndirin ve Kurun

1. [Visual Studio Code](https://code.visualstudio.com/) sitesinden indirin
2. Kurulumu tamamlayın

### 2. Ruby Eklentilerini Yükleyin

VS Code'u açın ve şu eklentileri yükleyin:

**Zorunlu Eklentiler:**
- **Ruby** (rebornix.ruby) - Ruby dil desteği
- **Ruby LSP** (Shopify.ruby-lsp) - Ruby dil sunucusu

**Önerilen Eklentiler:**
- **ERB Beautify** (aliariff.vscode-erb-beautify) - ERB dosyaları için formatlama
- **endwise** (endwise.endwise) - Ruby'de end otomatik ekleme
- **YAML** (redhat.vscode-yaml) - YAML dosyaları için destek

**Yükleme:**
1. VS Code'da `Ctrl+Shift+X` tuşlarına basın (Extensions)
2. Her eklenti adını arayın
3. "Install" butonuna tıklayın

## Projeyi Açma

### Yöntem 1: VS Code'dan Açma

1. VS Code'u açın
2. **File** → **Open Folder** (veya `Ctrl+K Ctrl+O`)
3. `C:\ozgur_proje\issue_lifecycle` klasörünü seçin
4. "Select Folder" butonuna tıklayın

### Yöntem 2: Dosya Gezgini'nden Açma

1. Windows Explorer'da `C:\ozgur_proje\issue_lifecycle` klasörüne gidin
2. Klasöre sağ tıklayın
3. **"Open with Code"** seçeneğini seçin

### Yöntem 3: Komut Satırından Açma

PowerShell'de:
```powershell
cd C:\ozgur_proje\issue_lifecycle
code .
```

## Proje Yapısını Anlama

VS Code'da açtığınızda şu yapıyı göreceksiniz:

```
issue_lifecycle/
├── .vscode/                    # VS Code ayarları (yeni eklendi)
│   ├── settings.json           # Proje ayarları
│   ├── extensions.json         # Önerilen eklentiler
│   └── launch.json            # Debug ayarları
├── app/
│   ├── controllers/
│   │   └── issue_lifecycle_controller.rb  # Ana controller
│   └── views/
│       ├── issue_lifecycle/
│       │   └── index.html.erb  # Ana sayfa view
│       └── settings/
│           └── _issue_lifecycle_settings.html.erb
├── assets/
│   ├── stylesheets/
│   │   └── issue_lifecycle.css
│   └── javascripts/
│       └── issue_lifecycle.js
├── config/
│   └── locales/
│       ├── en.yml
│       └── tr.yml
├── init.rb                      # Eklenti ana dosyası
└── README.md
```

## VS Code Özellikleri

### Syntax Highlighting

Ruby ve ERB dosyaları otomatik olarak renklendirilir:
- `.rb` dosyaları → Ruby syntax
- `.erb` dosyaları → ERB (Ruby + HTML) syntax
- `.yml` dosyaları → YAML syntax

### IntelliSense (Otomatik Tamamlama)

Ruby eklentileri yüklendikten sonra:
- Metod isimlerini otomatik tamamlar
- Parametre ipuçları gösterir
- Hata kontrolü yapar

### Dosya Gezgininde Arama

`Ctrl+P` tuşuna basarak dosya adıyla arama yapabilirsiniz:
- `controller` yazın → Controller dosyasını bulur
- `index.erb` yazın → View dosyasını bulur

### Kodda Arama

`Ctrl+Shift+F` ile tüm projede arama yapabilirsiniz:
- Değişken adları
- Metod isimleri
- String'ler

## Kod Düzenleme İpuçları

### 1. Otomatik Formatlama

Ruby dosyalarında:
- `Shift+Alt+F` → Tüm dosyayı formatla
- Sağ tık → "Format Document"

### 2. Kod Katlama

- `Ctrl+Shift+[` → Seçili bloğu katla
- `Ctrl+Shift+]` → Seçili bloğu aç

### 3. Çoklu Cursor

- `Alt+Click` → Birden fazla cursor
- `Ctrl+D` → Aynı kelimeyi seç

### 4. Hızlı Düzenleme

- `Ctrl+/` → Satırı yorum satırı yap/kaldır
- `Alt+Up/Down` → Satırı yukarı/aşağı taşı
- `Ctrl+Shift+K` → Satırı sil

## Debugging (Hata Ayıklama)

### Ruby Debugger Kurulumu

1. Gem yükleyin:
```powershell
gem install ruby-debug-ide
gem install debase
```

2. VS Code'da `F5` tuşuna basın
3. "Ruby: Attach Debugger" seçeneğini seçin

### Breakpoint Koyma

1. Kod satırının soluna tıklayın (kırmızı nokta görünür)
2. Debug modunda çalıştırın
3. Breakpoint'te durur ve değişkenleri inceleyebilirsiniz

## Terminal Kullanımı

VS Code içinde terminal açmak için:
- `Ctrl+`` (backtick tuşu)
- Veya **Terminal** → **New Terminal**

PowerShell, Command Prompt veya Git Bash kullanabilirsiniz.

## Git Entegrasyonu

VS Code Git desteği ile birlikte gelir:
- Sol panelde Source Control ikonu
- Değişiklikleri görebilir, commit yapabilirsiniz

## Yararlı Kısayollar

| Kısayol | Açıklama |
|---------|----------|
| `Ctrl+P` | Dosya arama |
| `Ctrl+Shift+F` | Tüm projede arama |
| `Ctrl+` ` | Terminal aç/kapat |
| `F5` | Debug başlat |
| `Ctrl+/` | Yorum satırı |
| `Alt+Up/Down` | Satır taşı |
| `Ctrl+D` | Aynı kelimeyi seç |
| `Shift+Alt+F` | Formatla |

## Sorun Giderme

### Ruby Eklentisi Çalışmıyor

1. VS Code'u yeniden başlatın
2. Ruby eklentisini yeniden yükleyin
3. Ruby yolunu kontrol edin:
   - `Ctrl+Shift+P` → "Ruby: Show Language Server Output"

### Syntax Highlighting Çalışmıyor

1. Dosya uzantısını kontrol edin (`.rb`, `.erb`)
2. Sağ alt köşede dil modunu kontrol edin
3. "Select Language Mode" ile doğru dili seçin

### IntelliSense Çalışmıyor

1. Ruby LSP eklentisinin yüklü olduğundan emin olun
2. `Ctrl+Shift+P` → "Ruby: Restart Language Server"

## Visual Studio (Full IDE) ile Açma

Visual Studio (Community/Professional) ile de açabilirsiniz, ancak Ruby desteği sınırlıdır:

1. Visual Studio'yu açın
2. **File** → **Open** → **Folder**
3. `issue_lifecycle` klasörünü seçin

**Not:** Visual Studio Code Ruby için daha iyi destek sunar.

## Önerilen Çalışma Akışı

1. **VS Code'u açın** ve projeyi yükleyin
2. **Ruby eklentilerini yükleyin**
3. **Dosyaları düzenleyin** (syntax highlighting otomatik)
4. **Terminal'de test edin** (Redmine'i çalıştırarak)
5. **Git ile versiyonlayın**

## Sonuç

Visual Studio Code, Ruby on Rails projeleri için mükemmel bir editördür. Tüm özelliklerini kullanarak verimli bir şekilde kod yazabilirsiniz.




