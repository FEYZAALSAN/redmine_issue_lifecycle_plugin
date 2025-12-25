# Redmine Issue Lifecycle Plugin
# Bu dosya eklentinin ana giriş noktasıdır
# Redmine'e eklentiyi tanıtır ve gerekli yapılandırmaları yapar

require 'redmine'

# Eklenti bilgilerini tanımla
Redmine::Plugin.register :issue_lifecycle do
  # Eklenti adı ve açıklaması
  name 'Issue Lifecycle Tracker'
  author 'Your Name'
  description 'İş kayıtlarının durum değişikliklerinin hayat döngüsünü takip eden eklenti'
  version '1.0.0'
  url ''
  author_url ''

  # Proje modülü olarak ekle (proje bazlı açılıp kapanabilmesi için)
  project_module :issue_lifecycle do
    # İzin tanımları
    permission :view_issue_lifecycle, { :issue_lifecycle => [:index, :show, :details] }, :public => true
    permission :manage_issue_lifecycle, { :issue_lifecycle => [:settings] }, :require => :member
  end

  # Proje ayarları menüsüne ekle
  settings :default => {
    'enabled_by_default' => true
  }, :partial => 'settings/issue_lifecycle_settings'
end

# Menü hook'unu ekle - proje menüsüne yeni link eklemek için
# Bu hook Redmine'in menü sistemine entegre olur
Rails.application.config.to_prepare do
  # Menü item'ını ekle
  Redmine::MenuManager.map :project_menu do |menu|
    # Issue Lifecycle linkini ekle
    # :last parametresi ile menünün sonuna eklenir
    menu.push :issue_lifecycle, 
              { :controller => 'issue_lifecycle', :action => 'index' },
              :param => :project_id,
              :caption => :label_issue_lifecycle,
              :after => :issues,
              :if => Proc.new { |p| User.current.allowed_to?(:view_issue_lifecycle, p) }
  end
end




