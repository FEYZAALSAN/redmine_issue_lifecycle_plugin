Redmine::Plugin.routes.store(:redmine_status_lifecycle) do
  get 'projects/:project_id/status_lifecycle', :to => 'status_lifecycle#index', :as => 'project_status_lifecycle'
end
