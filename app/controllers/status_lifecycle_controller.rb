class StatusLifecycleController < ApplicationController
  unloadable

  before_action :find_project, :authorize

  def index
    # Projedeki tum isleri, gecmisleri (journals) ve detaylariyla (details) birlikte cekelim.
    # N+1 problemini onlemek icin eager loading (includes) kullaniyoruz.
    @issues = @project.issues.includes(:journals => :details).all

    # Hesaplanan verileri tutacak yapilar
    @issue_lifecycles = {}   # Is basina detaylar
    @user_totals = Hash.new(0) # Kullanici basina sure toplami (Saniye cinsinden)
    @category_totals = Hash.new(0) # Kategori basina sure toplami

    @issues.each do |issue|
      lifecycle = calculate_lifecycle(issue)
      @issue_lifecycles[issue.id] = lifecycle
      
      # Istatistikleri topla
      lifecycle[:statuses].each do |status_name, duration|
        # Kategori bazli toplam
        category_name = issue.category ? issue.category.name : 'Kategorisiz'
        @category_totals[[category_name, status_name]] += duration

        # Atanan kullanici bazli toplam (Son atanan kisiye gore varsayiyoruz, 
        # daha karmasik analizde her status degisikligini yapan kisiye bakilabilir ama 
        # talepte "durum degisikligini hangi kullanicinin yaptigi" listelenecek denmis, 
        # toplamlar icin "kullaniciya gore gruplanarak" denmis. 
        # Burada isin su anki sahibine gore degil, o durumu yaratan kisiye gore mi yoksa 
        # o durumda beklemesinden sorumlu kisiye gore mi?
        # Basitlik adina: Isi o anki durumunda tutan kisi (assigned_to) uzerinden gidelim.
        # Veya daha dogrusu: O islem kimin uzerindeyken o sure gecti?
        # Redmine'de gecmis kayitlarinda isin kime atandigi da duser.
        # Lakin "Total" grafikler icin genellikle "Is kime aitse onun hanesine yaz" mantigi daha yaygindir.
        # Simdilik isin su anki sahibini (assigned_to) baz alalim.
        user_name = issue.assigned_to ? issue.assigned_to.name : 'Atanmamis'
        @user_totals[[user_name, status_name]] += duration
      end
    end
    
    # View tarafinda kullanilmak uzere JSON formatina yakin veriler hazirlayabiliriz
  end

  private

  def find_project
    @project = Project.find(params[:project_id])
  rescue ActiveRecord::RecordNotFound
    render_404
  end

  # Bir isin yasam dongusunu hesaplar
  def calculate_lifecycle(issue)
    history = []
    # Baslangic durmu: Isin yaratildigi an
    current_status = issue.status  # Guncel durum (fallback icin)
    
    # 'status_id' degisikligi olan journallari bulalim
    # Redmine JournalDetail tablosunda 'prop_key' = 'status_id' olur.
    status_changes = []
    
    # Ilk durum is yaratildiginda belirlenir (default status).
    # Bunu bulmak zor olabilir, o yuzden tersten gidelim veya Journal'lari kronolojik tarayalim.
    
    # Isin yaratilis zamani
    last_time = issue.created_on
    
    # Varsayilan ilk durum (Genellikle 'New' / 'Yeni')
    # Bunu bulmak icin ilk status degisikliginin 'old_value'suna bakabiliriz.
    # Eger hic status degisikligi yoksa isin o anki statusunde gecen sure = Time.now - created_on
    
    initial_status_name = "Ilk Durum" # Bilinmiyor
    
    # Tum journallari tarih sirasina gore alalim
    journals = issue.journals.sort_by(&:created_on)
    
    issue_status_durations = Hash.new(0)
    
    # Ilk statuyu bulmaya calisalim.
    # Ilk status degisikligini bulalim mapleyelim
    first_status_change = journals.map(&:details).flatten.find {|d| d.prop_key == 'status_id'}
    
    if first_status_change
       # Eger status degistiyse, eski deger (old_value) isin baslangic statusudur.
       # Redmine journal detail old_value ID degeri tutar. Ismini bulmak icin Status tablosuna bakmaliyiz ama
       # performans icin burada DB sorgusu atmak yerine cachelemek lazim. 
       # Basitlik icin IssueStatus.find(id).name diyecegiz ama N+1 olmamasi icin tum statusleri hafizaya alsak iyi olur.
       # Simdilik DB'den cekelim, Rails cache mekanizmasi devreye girer umarim.
       begin
         initial_status = IssueStatus.find(first_status_change.old_value.to_i)
         current_status_name = initial_status.name
       rescue
         current_status_name = "Bilinmiyor (#{first_status_change.old_value})"
       end
    else
       # Hic degismediyse su anki status baslangic statusudur.
       current_status_name = issue.status.name
    end

    table_rows = []

    journals.each do |journal|
       # Bu journalda status degisikligi var mi?
       status_detail = journal.details.find { |d| d.prop_key == 'status_id' }
       
       # Sureyi hesapla (Bu journalin tarihi - bir onceki islem tarihi)
       duration = journal.created_on - last_time
       
       # Bu sure boyunca is 'current_status_name' durumundaydi.
       issue_status_durations[current_status_name] += duration
       
       author = journal.user ? journal.user.name : "Anonim"
       
       # Gecmis tablosu icin kayit (Opsiyonel, detay gorunumde kullanilabilir)
       if status_detail || duration > 0 # Her islem kayda deger
         table_rows << {
           :status => current_status_name,
           :duration => duration,
           :changed_by => author,
           :time => journal.created_on,
           :new_status => status_detail ? IssueStatus.find_by_id(status_detail.value.to_i)&.name : nil
         }
       end

       # Eger status degistiyse guncel durumu guncelle
       if status_detail
         begin
           new_st = IssueStatus.find(status_detail.value.to_i)
           current_status_name = new_st.name
         rescue
           current_status_name = "Silinmis Durum"
         end
       end
       
       last_time = journal.created_on
    end
    
    # Son islemden su ana kadar gecen sure
    if !issue.closed?
      time_now = Time.now
      duration = time_now - last_time
      issue_status_durations[current_status_name] += duration
      
      table_rows << {
           :status => current_status_name,
           :duration => duration,
           :changed_by => "-",
           :time => time_now,
           :new_status => "Halen"
      }
    end

    {
      :statuses => issue_status_durations,
      :history => table_rows,
      :subject => issue.subject,
      :author => issue.author.name
    }
  end
end
