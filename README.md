# Redmine Issue Lifecycle Plugin

Redmine iş takip sistemi için geliştirilmiş bir eklentidir. Bu eklenti, projelerdeki iş kayıtlarının (issue) durum değişikliklerinin hayat döngüsünü takip eder ve görselleştirir.

## Özellikler

### Temel Özellikler

- **Proje Menüsü Entegrasyonu**: Her proje için üst menüye (Overview, Issues, Wiki vs. linklerinin olduğu menü) yeni bir "İş Hayat Döngüsü" bağlantısı ekler
- **Durum Değişiklikleri Takibi**: Tüm işler için hangi iş durumunda ne kadar zaman geçirildiğini gösterir
- **Detaylı Bilgi**: İş kategorisi, durum değişikliğini yapan kullanıcı bilgilerini listeler
- **Sıralama**: Sonuçlar iş numarası, her durum için harcanan zaman, kullanıcı için arayüzden sıralanabilir
- **Gruplama**: Proje içindeki tüm işler için iş kategorisi ve kullanıcıya göre gruplanarak toplamlar listelenebilir

### Ek Özellikler

- **Proje Bazlı Açma/Kapama**: Eklenti proje bazlı açılıp kapatılabilir
- **İş Detay Görünümü**: Bir işe tıklandığında iş durumu zamanlarının aynı sayfa üzerinde (kayarak açılan panel) görsel olarak gösterilmesi (pie chart)
- **Grafik Görselleştirmeleri**: 
  - Tüm proje için iş durumu zaman toplamlarının kullanıcıya göre gruplanarak görsel olarak gösterilmesi (pie chart)
  - Tüm proje için iş durumu zaman toplamlarının iş kategorisine göre gruplanarak görsel olarak gösterilmesi (bar chart)

## Kurulum

1. Eklentiyi Redmine'in `plugins` dizinine kopyalayın:
   ```bash
   cp -r issue_lifecycle /path/to/redmine/plugins/
   ```

2. Redmine'i yeniden başlatın (Passenger, Unicorn, Thin vb. kullanıyorsanız)

3. Veritabanı migration'larını çalıştırın (gerekirse):
   ```bash
   cd /path/to/redmine
   rake redmine:plugins:migrate RAILS_ENV=production
   ```

4. Proje ayarlarından modülü etkinleştirin:
   - Proje → Settings → Modules
   - "Issue Lifecycle Tracker" modülünü işaretleyin

## Kullanım

1. Bir projeye gidin
2. Üst menüden "İş Hayat Döngüsü" linkine tıklayın
3. Sayfada tüm işlerin durum değişiklikleri listelenir
4. Tablo başlıklarına tıklayarak sıralama yapabilirsiniz
5. Filtreleme bölümünden kategori ve kullanıcıya göre filtreleme yapabilirsiniz
6. Bir işin "İş Detayları" butonuna tıklayarak o işin detaylı durum zamanlarını görebilirsiniz
7. Sayfanın alt kısmında kategori ve kullanıcı bazlı grafik görselleştirmeleri bulunur

## Teknik Detaylar

### Mimari

- **Controller**: `app/controllers/issue_lifecycle_controller.rb` - Tüm HTTP isteklerini yönetir
- **Views**: `app/views/issue_lifecycle/` - Kullanıcı arayüzü dosyaları
- **Assets**: 
  - `assets/stylesheets/issue_lifecycle.css` - Stil dosyası
  - `assets/javascripts/issue_lifecycle.js` - JavaScript işlevselliği
- **Locales**: `config/locales/` - Çoklu dil desteği (Türkçe ve İngilizce)

### Performans Optimizasyonları

- **Eager Loading**: N+1 sorgu problemini önlemek için `includes` kullanılır
- **Veri Tekrar Kullanımı**: Kategori ve kullanıcı toplamları hesaplanırken veri tekrar hesaplanmaz
- **Veritabanı Sorguları**: Tek sorguda tüm gerekli veriler alınır

### Kullanılan Teknolojiler

- **Chart.js**: Grafik görselleştirmeleri için kullanılan açık kaynak kütüphane (MIT lisansı)
  - CDN üzerinden yüklenir: `https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.min.js`

### Kod Standartları

- Ruby kod standartlarına uygun yazılmıştır
- Her metod ve önemli kod satırları yorumlanmıştır
- Performans için optimize edilmiştir

## Gereksinimler

- Redmine 4.0 veya üzeri
- Ruby 2.5 veya üzeri
- İnternet bağlantısı (Chart.js CDN'den yüklenir)

## Lisans

Bu eklenti özgür ve açık kaynak kodludur. Tüm kullanılan kütüphaneler açık kaynak lisanslıdır.

## Geliştirme

### Dosya Yapısı

```
issue_lifecycle/
├── init.rb                          # Eklenti ana dosyası
├── README.md                        # Bu dosya
├── app/
│   ├── controllers/
│   │   └── issue_lifecycle_controller.rb
│   └── views/
│       ├── issue_lifecycle/
│       │   └── index.html.erb
│       └── settings/
│           └── _issue_lifecycle_settings.html.erb
├── assets/
│   ├── stylesheets/
│   │   └── issue_lifecycle.css
│   └── javascripts/
│       └── issue_lifecycle.js
└── config/
    └── locales/
        ├── en.yml
        └── tr.yml
```

### Yeni Özellik Ekleme

1. Controller'a yeni action ekleyin
2. Gerekli view dosyasını oluşturun
3. Route'ları kontrol edin (Redmine otomatik route oluşturur)
4. İzinleri `init.rb` dosyasında tanımlayın

## Sorun Giderme

### Menü Görünmüyor

- Proje ayarlarından modülün etkinleştirildiğinden emin olun
- Kullanıcının `view_issue_lifecycle` iznine sahip olduğundan emin olun
- Redmine'i yeniden başlatın

### Grafikler Görünmüyor

- İnternet bağlantınızı kontrol edin (Chart.js CDN'den yüklenir)
- Tarayıcı konsolunda hata olup olmadığını kontrol edin

### Veri Görünmüyor

- Projede iş kayıtları olduğundan emin olun
- İşlerin durum değişikliği geçmişi olduğundan emin olun

## Destek

Sorunlar için GitHub Issues kullanabilirsiniz veya geliştirici ile iletişime geçebilirsiniz.

## Versiyon Geçmişi

### 1.0.0
- İlk sürüm
- Temel özellikler
- Grafik görselleştirmeleri
- Proje bazlı açma/kapama




