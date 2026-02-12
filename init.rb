require 'redmine'

Redmine::Plugin.register :redmine_status_lifecycle do
  name 'Redmine Status Lifecycle Plugin'
  author 'Ozgur Proje'
  description 'Is durum degisikliklerinin yasam dongusunu gorsellestiren eklenti.'
  version '0.0.1'
  url 'https://github.com/ozgur_proje/redmine_status_lifecycle'
  author_url 'https://github.com/ozgur_proje'

  # Proje modulu olarak etkinlestirilebilmesi icin
  project_module :status_lifecycle do
    permission :view_status_lifecycle, :status_lifecycle => :index
  end

  # Proje menusune yeni bir sekme ekler
  menu :project_menu, :status_lifecycle, { :controller => 'status_lifecycle', :action => 'index' }, :caption => 'İş Yaşam Döngüsü', :after => :activity, :param => :project_id
end
