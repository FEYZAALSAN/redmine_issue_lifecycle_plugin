# Fresh Redmine Kurulum Rehberi ve Teknik Kararlar

Bu belge, "redmine_issue_lifecycle_plugin" eklentisini sıfır (clean) bir Redmine kurulumuna adım adım nasıl yükleyeceğinizi, geliştirirken yaptığımız teknik seçimleri ve bu seçimlerin nedenlerini açıklar. Bu dosya proje deposuna eklendi.

---

## Özet

Amaç: Eklentiyi bağımsız, IDE gerektirmeyen, tekrarlanabilir adımlarla temiz bir Redmine üzerine kurmak.
Hedefler:
- Kod standartlarına uygun kurulum ve çalışma
- Artan kayıt sayısı ile performansın korunması
- Her eklenen satır kodun ne yaptığı ve neden eklendiğinin belgelenmesi
- Yalnızca özgür/açık kaynaklı üçüncü parti yazılımların kullanılması

---

## Önkoşullar

- Docker ve Docker Compose (yerel kurulum için) — alternatif olarak doğrudan bir Linux sunucuda Redmine kurulumu yapılabilir.
- Git
- (Opsiyonel) Bir veritabanı sunucusu (PostgreSQL veya MySQL). Docker yöntemi bu gereksinimi otomatik sağlar.

Not: Docker kullanımı IDE gerektirmez; terminal üzerinden tüm adımlar yürütülebilir.

---

## Hızlı Kurulum (Docker ile, IDE gerektirmez)

1. Depoyu klonlayın:

```bash
git clone https://github.com/FEYZAALSAN/redmine_issue_lifecycle_plugin.git
cd redmine_issue_lifecycle_plugin
```

2. Hazır bir Redmine + PostgreSQL docker-compose dosyası oluşturun ya da var ise kullanın. Repo içinde var olan `docker-compose.yml` küçük bir yardım sağlar. Örnek (kendi ortamınıza göre düzenleyin):

```yaml
version: "3.8"
services:
  db:
    image: postgres:14
    environment:
      POSTGRES_DB: redmine
      POSTGRES_USER: redmine
      POSTGRES_PASSWORD: redmine
    volumes:
      - redmine_db_data:/var/lib/postgresql/data

  redmine:
    image: redmine:4.2
    depends_on:
      - db
    environment:
      REDMINE_DB_POSTGRES: db
      REDMINE_DB_DATABASE: redmine
      REDMINE_DB_USERNAME: redmine
      REDMINE_DB_PASSWORD: redmine
    ports:
      - "3000:3000"
    volumes:
      - ./issue_lifecycle:/usr/src/redmine/plugins/issue_lifecycle:ro

volumes:
  redmine_db_data:
```

Açıklama: plugin klasörünü container içine salt-readonly (ro) olarak bağlamak, geliştirmenin dışında kullanım için güvenlidir. Geliştirme sırasında yazma izni isteniyorsa `:ro` kaldırılabilir.

3. Servisleri başlatın:

```bash
docker-compose up -d
```

4. Redmine container çalıştıktan sonra (ilk başlangıç birkaç saniye sürebilir) aşağıdaki komutla plugin migrationlarını çalıştırın:

```bash
# Container içinde migration çalıştırmak için
docker-compose exec redmine bash -lc "rake redmine:plugins:migrate RAILS_ENV=production"
```

5. Redmine'i yeniden başlatın (container yeniden başlatma yeterli):

```bash
docker-compose restart redmine
```

6. Tarayıcıda `http://localhost:3000` adresine gidip admin panelden proje ayarlarına girerek ilgili projelerde "Issue Lifecycle Tracker" modülünü etkinleştirin.

Not: Eğer plugin host makinede düzenlenip anında container içinde görmek isteniyorsa `docker-compose.yml`'deki volume bağlamasını yazılabilir (`:rw`) yapın.

---

## Manuel Kurulum (IDE gerektirmeyen, sunucu üzerinde)

1. Redmine kurulumu (dokümantasyona uygun olarak PostgreSQL/MySQL kurun, Redmine'i indirip yapılandırın).
2. Reponuzdan `issue_lifecycle` klasörünü Redmine'in `plugins/` dizinine kopyalayın:

```bash
cp -r /path/to/cloned/repo/issue_lifecycle /path/to/redmine/plugins/
```

3. Gerekliyse `bundle install` çalıştırın (plugin ek gem gerektiriyorsa):

```bash
cd /path/to/redmine
bundle install --without development test
```

4. Migrationları çalıştırın:

```bash
rake redmine:plugins:migrate RAILS_ENV=production
```

5. Web sunucunuzu yeniden başlatın (Passenger/Unicorn/Puma vb.).

---

## Doğrulama

- Giriş yapıp bir projeye gidin → Settings → Modules bölümünde "Issue Lifecycle Tracker" görünüyor ve etkinleştirilebilir olmalı.
- Üst menüde "İş Hayat Döngüsü" linki çıkmalı.
- Birkaç issue oluşturup statü değişiklikleri yapın; eklenti sayfasında statü zamanları ve görseller (Chart.js ile) görünmeli.

---

## Performans ve Ölçeklenebilirlik Rehberi

Eklenti uzun vadede çok sayıda issue ve durum değişikliği ile çalışacağı için aşağıdaki önlemler alındı/önerilmektedir:

1. Veritabanı Sorgu Optimizasyonu
   - N+1 problemini önlemek için ActiveRecord `includes` kullanın. Her controller action'ında hangi ilişkilerin gerektiğini belirleyip yalnızca onları yükleyin.
   - İhtiyaç duyulmayan sütunları seçmeyin; karmaşık raporlar için `select` ile sadece gerekli alanları alın.

2. Toplu Hesaplamalar ve Cache
   - Kullanıcı/kategori toplamları gibi pahalı sorgular için Rails cache (memcached/Redis) kullanın.
   - Raporlar gerçek zamanlı olmak zorunda değilse, periyodik background job (Sidekiq veya ActiveJob + cron) ile özet tablolar güncellensin.

3. Paginasyon ve Limit
   - Uzun listeleri sayfalandırın; arayüzde default limit koyun (ör. 50/100 satır).

4. İndeksleme
   - Sorgularda kullanılan kolonlara (issue_id, status_id, user_id, değişiklik zamanı vs.) uygun veritabanı indeksleri ekleyin.

5. Ağ ve Asset Yönetimi
   - Chart.js CDN üzerinden yükleniyor; offline/kapalı ortamlarda, Chart.js'yi proje içinde MIT lisanslı olarak depolayabilirsiniz.

6. Test ve Benchmark
   - Yük testi yapın (ör. JMeter veya hey/ab) ve pahalı action'ları tespit ederek önceliklendirin.

---

## Kod Standartları ve Geliştirme Politikası

1. Ruby / Rails Stil Rehberi
   - Ruby Style Guide takip edilecek (ör. rubocop konfigürasyonu eklenmeli).
   - Metotlar 10-15 satırı aşmamalı, tek sorumluluk prensibi.

2. Yorumlar ve Satır Bazlı Açıklama
   - Projede eklenen her metod ve karmaşık satır için tek satırlık açıklama eklenmeli. Her dosya başına kısa amaç açıklaması.

3. Testler
   - Kritik iş mantığı için birim testleri (RSpec) ekleyin. Migration sonrası veri bütünlüğünü doğrulayan entegrasyon testleri önerilir.

4. Açık Kaynak Kütüphaneler
   - Projede yalnızca açık kaynak (MIT, BSD, Apache v2, vb.) lisanslı bağımlılıklar kullanıldı. Chart.js MIT lisanslıdır.

5. Sürümleme ve Değişiklik Kaydı
   - Semantic Versioning (MAJOR.MINOR.PATCH) kullanılmalı.
   - Her PR açıklamasında hangi satırlar/sınıflar eklendiği ve neden eklendiği özetlenmeli.

---

## Teknik Seçimler ve Gerekçeler (Detaylı)

1. Docker ile Çalışma (Neden?)
   - Tekrar üretilebilir, temiz kurulum sağlar.
   - Geliştirici bilgisayarında farklı DB/OS konfigürasyonlarından bağımsız olma imkânı.
   - IDE gereksinimini ortadan kaldırır: sadece terminal ve Docker yeterli.

2. Chart.js (Neden?)
   - MIT lisanslı, hafif ve kolay entegre edilebilir.
   - CDN üzerinden yüklenmesi ilk kurulum kolaylığı sağlar; offline ortamlar için dosya projeye eklenebilir.

3. ActiveRecord `includes` ve Sorgu Optimizasyonları
   - N+1 sorununu önlemek için en etkili ve Rails-idiomatik yol.
   - Tek sorguda ilişkili kaynakları çekerek veritabanı çağrılarını azaltır.

4. Arkaplan işler (Sidekiq/ActiveJob)
   - Büyük veri setlerinde anlık hesaplama, kullanıcı deneyimini yavaşlatır.
   - Özet hesaplamalarını arkaplanda yapmak; UI'ya hazır veriyi sunmak daha ölçeklenebilir.

5. Cache (Redis/Memcached)
   - Hesaplanan raporlar ve özetler sıkça kullanıldığında bellek cache ile hızlı servis edilebilir.

6. Salt-ReadOnly Volume (docker-compose)
   - Üretimde plugin dosyalarının container içinden değişmemesi güvenlik açısından tercih edilir. Geliştirme için dev modda writable mount önerilir.

7. Açık Kaynak İlkesi
   - Projede yalnızca açık kaynak bağımlılıklar kullanılması talimatına uyulmuştur; dolayısıyla lisans uyumluluğu korunur.

---

## Geliştirme Sırasında Her Satırın Açıklanması

- Geliştiricilerden beklenen pratik: her eklenen metodun başına kısa açıklama, karmaşık bloklar için inline yorum.
- Commit mesajları her iş için net olmalı: "[dosya.rb] Metod X eklendi - amaç: Y".
- Daha büyük değişiklikler için tasarım kararı (ADR - Architecture Decision Record) tutulmalı.

---

## Test ve Doğrulama Adımları

1. Docker ile başlattıktan sonra örnek veri oluşturun (Redmine UI veya script ile).
2. Birkaç issue oluşturup status değişiklikleri uygulayın.
3. Eklenti sayfasında beklenen toplamlar, grafikler ve detay panelinin doğru çalıştığını kontrol edin.
4. Büyük veri senaryosu için (ör. 50k issue, 200k status change) özet hesaplamaları için background job ve cache akışını test edin.

---

## Ek: Mail İçin Kısa Teknik Özet (E-posta gövdesine eklenebilecek)

- Uygulama Docker ile temiz Redmine kurulumuna hızlıca eklenebilir. Docker Compose örneği repo içinde bulunuyor.
- Performans için sorgu optimizasyonu (`includes`, select), indeksleme, cache ve background job stratejileri önerildi.
- Yalnızca açık kaynak kütüphaneler kullanıldı (örn. Chart.js - MIT).
- Geliştirme sırasında her satır için açıklama, rubocop konfigürasyonu ve RSpec testleri eklenmesi tavsiye edilir.

---

## Bu depo içinde eklediğim dosya

- `INSTALLATION_ON_FRESH_REDMINE.md` — (bu dosya)


---
