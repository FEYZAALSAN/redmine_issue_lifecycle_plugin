# Redmine Status Lifecycle Plugin

Bu eklenti, Redmine üzerindeki işlerin (issues) durum değişikliklerini analiz eder ve görselleştirir. Hangi işin hangi durumda ne kadar beklediğini, kullanıcı ve kategori bazlı raporlarla sunar.

## Özellikler

*   **Proje Bazlı Etkinleştirme**: Her proje için ayrı ayrı açılıp kapatılabilir.
*   **Yaşam Döngüsü Analizi**: İşlerin "Yeni", "Atandı", "Çözüldü" gibi durumlarda ne kadar süre geçirdiğini hesaplar.
*   **Görsel Raporlar**:
    *   Kullanıcı bazında toplam durum süreleri dağılımı (Bar Grafik).
    *   Kategori bazında toplam durum süreleri dağılımı (Bar Grafik).
    *   İş detayında durum süreleri dağılımı (Pasta Grafik).
*   **Detaylı Liste**: Sıralanabilir iş listesi ve detay modal penceresi.

## Kurulum

Bu eklentiyi kurmak için aşağıdaki adımları izleyin:

1.  **Eklentiyi İndirin/Kopyalayın**:
    Bu klasörü (`redmine_status_lifecycle`), Redmine kurulumunuzun bulunduğu dizindeki `plugins` klasörüne kopyalayın.
    
    Örnek yol: `/var/www/redmine/plugins/redmine_status_lifecycle`

2.  **Redmine'i Yeniden Başlatın**:
    Eklentinin tanınması için Redmine uygulamasını yeniden başlatmanız (restart) gerekir.
    
    ```bash
    # Örnek (Passenger kullanıyorsanız)
    touch /var/www/redmine/tmp/restart.txt
    ```

3.  **Proje Modülünü Etkinleştirin**:
    *   Redmine'de yönetici veya proje yöneticisi olarak oturum açın.
    *   Eklentiyi kullanmak istediğiniz Projeye gidin.
    *   **Ayarlar** (Settings) -> **Modüller** (Modules) sekmesine tıklayın.
    *   **"Status Lifecycle"** kutucuğunu işaretleyin ve **Kaydet**'e tıklayın.

4.  **Kullanıma Başlayın**:
    Proje menüsünde (üstte "İşler", "Wiki" vb. yanında) **"İş Yaşam Döngüsü"** (Issue Lifecycle) sekmesini göreceksiniz.

## Gereksinimler

*   Redmine 4.x veya 5.x
*   Ruby 2.5+
*   Tarayıcıda Javascript etkin olmalıdır (Grafikler için).

## Notlar

*   Eklenti, `Chart.js` kütüphanesini CDN üzerinden (`https://cdn.jsdelivr.net/npm/chart.js`) çeker. Eğer internet erişimi olmayan bir sunucuda kullanacaksanız, `chart.js` dosyasını indirip `assets/javascripts/` klasörüne koymanız ve `index.html.erb` dosyasındaki script yolunu güncellemeniz gerekebilir.
