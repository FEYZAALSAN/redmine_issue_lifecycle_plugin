# Issue Lifecycle Controller
# Bu controller, iş hayat döngüsü sayfasının iş mantığını yönetir
# Tüm HTTP isteklerini karşılar ve veri işlemlerini yapar

class IssueLifecycleController < ApplicationController
  # Redmine'in proje bazlı erişim kontrolünü kullan
  before_action :find_project
  # Proje modülünün aktif olup olmadığını kontrol et (önce modül kontrolü)
  before_action :check_module_enabled
  # Kullanıcının bu sayfaya erişim yetkisi olup olmadığını kontrol et
  before_action :authorize_global, :only => [:index, :show, :details]

  # Ana sayfa - tüm işlerin hayat döngüsü listesi
  def index
    # AJAX isteği ise JSON formatında veri döndür (sıralama ve filtreleme için)
    if request.xhr?
      render_json_response
      return
    end

    # Normal sayfa yükleme - tüm verileri hazırla
    prepare_index_data
  end

  # Tek bir işin detaylarını göster
  def show
    @issue = Issue.find(params[:issue_id])
    # Bu işin projeye ait olduğunu doğrula
    unless @issue.project == @project
      render_404
      return
    end

    # İşin durum değişikliklerini ve zaman bilgilerini hesapla
    @status_times = calculate_issue_status_times(@issue)
  end

  # AJAX endpoint - iş detaylarını JSON olarak döndür
  # Rails'in respond_to pattern'ini kullanarak JSON yanıtı döndürür
  def details
    @issue = Issue.find(params[:issue_id])
    unless @issue.project == @project
      render_404
      return
    end

    # İşin durum zamanlarını hesapla
    status_times = calculate_issue_status_times(@issue)
    
    # JSON formatında yanıt döndür
    # Rails'in render :json kullanarak otomatik JSON serialization yapar
    respond_to do |format|
      format.json {
        render :json => {
          :issue_id => @issue.id,
          :subject => @issue.subject,
          :status_times => status_times,
          :total_time => status_times.sum { |st| st[:time_spent] }
        }
      }
    end
  end

  # Proje ayarları sayfası
  def settings
    # Sadece proje üyeleri ayarları değiştirebilir
    authorize_global
    if request.post?
      # Ayarları kaydet
      @project.enabled_modules << EnabledModule.new(:name => 'issue_lifecycle') unless @project.module_enabled?(:issue_lifecycle)
      @project.save
      redirect_to :action => 'index'
    end
  end

  private

  # Projeyi bul - Redmine'in standart yöntemi
  # Bu metod her action'dan önce çalışır ve projeyi @project değişkenine yükler
  def find_project
    @project = Project.find(params[:project_id])
  rescue ActiveRecord::RecordNotFound
    # Proje bulunamazsa 404 hatası döndür
    render_404
  end

  # Modülün aktif olup olmadığını kontrol et
  # Bu metod proje bazlı açma/kapama özelliğini sağlar
  def check_module_enabled
    unless @project.module_enabled?(:issue_lifecycle)
      # Modül aktif değilse 404 hatası döndür
      render_404
    end
  end

  # Yetkilendirme kontrolü - Redmine'in standart authorize metodunu kullan
  # Bu metod kullanıcının view_issue_lifecycle iznine sahip olup olmadığını kontrol eder
  def authorize_global
    authorize
  end

  # Ana sayfa için verileri hazırla
  def prepare_index_data
    # Tüm işleri ve durum zamanlarını hesapla
    @issues_data = calculate_all_issues_data
    
    # Kategoriye göre gruplanmış toplamlar (performans için veriyi tekrar hesaplamadan kullan)
    @category_totals = calculate_category_totals(@issues_data)
    
    # Kullanıcıya göre gruplanmış toplamlar (performans için veriyi tekrar hesaplamadan kullan)
    @user_totals = calculate_user_totals(@issues_data)
  end

  # AJAX isteği için JSON yanıtı hazırla
  def render_json_response
    # Sıralama parametrelerini al
    sort_column = params[:sort] || 'issue_id'
    sort_direction = params[:direction] || 'asc'
    
    # Filtreleme parametrelerini al
    filter_category = params[:category_id].present? ? params[:category_id].to_i : nil
    filter_user = params[:user_id].present? ? params[:user_id].to_i : nil
    
    # Verileri hesapla ve filtrele
    data = calculate_all_issues_data
    
    # Filtreleme uygula
    data = data.select { |d| d[:category_id] == filter_category } if filter_category
    data = data.select { |d| d[:user_id] == filter_user } if filter_user
    
    # Sıralama uygula
    data.sort! do |a, b|
      a_val = a[sort_column.to_sym]
      b_val = b[sort_column.to_sym]
      
      # Sayısal değerler için doğru sıralama
      if sort_column.include?('time') || sort_column == 'issue_id'
        result = a_val <=> b_val
      else
        result = a_val.to_s <=> b_val.to_s
      end
      
      sort_direction == 'desc' ? -result : result
    end
    
    render :json => {
      :data => data,
      :category_totals => calculate_category_totals(data),
      :user_totals => calculate_user_totals(data)
    }
  end

  # Tüm işler için durum zamanlarını hesapla
  # Bu metod performans için optimize edilmiştir - tek sorguda tüm verileri alır
  def calculate_all_issues_data
    # Projedeki tüm işleri al
    issues = @project.issues.includes(:status, :category, :journals => [:user, :details])
    
    # Her iş için durum zamanlarını hesapla
    issues.map do |issue|
      status_times = calculate_issue_status_times(issue)
      
      # Her durum için toplam zamanı hesapla
      total_time = status_times.sum { |st| st[:time_spent] }
      
      # İlk durum değişikliğini bul (kullanıcı bilgisi için)
      # Kullanıcı bilgisi olan ilk değişikliği bul (nil olmayan user_id'li)
      first_change = status_times.find { |st| st[:user_id].present? } || status_times.first
      
      {
        :issue_id => issue.id,
        :issue_number => "##{issue.id}",
        :subject => issue.subject,
        :category_id => issue.category_id,
        :category_name => issue.category&.name || l(:label_none),
        :total_time => total_time,
        :status_times => status_times,
        :user_id => first_change ? first_change[:user_id] : nil,
        :user_name => first_change ? first_change[:user_name] : l(:label_none)
      }
    end
  end

  # Tek bir iş için durum zamanlarını hesapla
  # Bu metod işin journal (günlük) kayıtlarını analiz eder
  def calculate_issue_status_times(issue)
    # İşin tüm journal kayıtlarını al (durum değişiklikleri burada)
    # Performans için includes kullanarak N+1 sorgu problemini önle
    journals = issue.journals.includes(:user, :details)
                    .order("journals.created_on ASC")
                    .to_a
    
    # Durum değişikliği içeren journal'ları filtrele
    status_journals = journals.select do |journal|
      journal.details.any? { |d| d.prop_key == 'status_id' }
    end
    
    # İşin başlangıç durumu (oluşturulduğu andaki durum)
    current_status_id = issue.status_id
    current_time = issue.created_on
    status_times = []
    
    # Durum değişikliklerini işle
    status_journals.each do |journal|
      # Durum değişikliği detayını bul
      status_detail = journal.details.find { |d| d.prop_key == 'status_id' }
      next unless status_detail
      
      # Önceki durum ID'si (eski değer)
      old_status_id = status_detail.old_value.to_i
      # Yeni durum ID'si
      new_status_id = status_detail.value.to_i
      
      # Durum değişikliği zamanı
      change_time = journal.created_on
      
      # Önceki durumda geçen süreyi hesapla (eğer önceki durum varsa)
      if old_status_id > 0 && current_time < change_time
        time_spent = change_time - current_time
        if time_spent > 0
          # Durum adını cache'den al (performans için)
          status_name = IssueStatus.find_by_id(old_status_id)&.name || "Unknown"
          
          status_times << {
            :status_id => old_status_id,
            :status_name => status_name,
            :time_spent => time_spent,
            :time_spent_hours => (time_spent / 3600.0).round(2),
            :user_id => journal.user_id,
            :user_name => journal.user&.name || l(:label_none),
            :changed_at => change_time
          }
        end
      end
      
      # Zamanı ve durumu güncelle
      current_time = change_time
      current_status_id = new_status_id
    end
    
    # Son durumda geçen süreyi hesapla (şu anki zaman - son değişiklik zamanı)
    if current_time < Time.now && current_status_id > 0
      current_status = IssueStatus.find_by_id(current_status_id) || issue.status
      time_spent = Time.now - current_time
      if time_spent > 0
        status_times << {
          :status_id => current_status.id,
          :status_name => current_status.name,
          :time_spent => time_spent,
          :time_spent_hours => (time_spent / 3600.0).round(2),
          :user_id => nil,
          :user_name => l(:label_current),
          :changed_at => Time.now
        }
      end
    end
    
    status_times
  end

  # Kategoriye göre toplamları hesapla
  # Performans optimizasyonu: veriyi parametre olarak al (tekrar hesaplama yapmaz)
  def calculate_category_totals(data = nil)
    data ||= calculate_all_issues_data
    totals = {}
    
    data.each do |issue_data|
      category_id = issue_data[:category_id]
      category_name = issue_data[:category_name]
      
      totals[category_id] ||= {
        :category_id => category_id,
        :category_name => category_name,
        :total_time => 0,
        :total_time_hours => 0,
        :issue_count => 0
      }
      
      totals[category_id][:total_time] += issue_data[:total_time] || 0
      totals[category_id][:issue_count] += 1
    end
    
    # Saat cinsine çevir
    totals.each do |k, v|
      v[:total_time_hours] = (v[:total_time] / 3600.0).round(2)
    end
    
    totals.values
  end

  # Kullanıcıya göre toplamları hesapla
  # Performans optimizasyonu: veriyi parametre olarak al (tekrar hesaplama yapmaz)
  def calculate_user_totals(data = nil)
    data ||= calculate_all_issues_data
    totals = {}
    
    data.each do |issue_data|
      user_id = issue_data[:user_id]
      user_name = issue_data[:user_name]
      
      totals[user_id] ||= {
        :user_id => user_id,
        :user_name => user_name,
        :total_time => 0,
        :total_time_hours => 0,
        :issue_count => 0
      }
      
      totals[user_id][:total_time] += issue_data[:total_time] || 0
      totals[user_id][:issue_count] += 1
    end
    
    # Saat cinsine çevir
    totals.each do |k, v|
      v[:total_time_hours] = (v[:total_time] / 3600.0).round(2)
    end
    
    totals.values
  end
end

