Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check
  namespace :api do
    namespace :v1 do
      resources :imports, only: [ :create ], controller: "imports"

      resources :restaurants do
        resources :menus, shallow: true
      end

      resources :menus, only: [] do
        resources :menu_items, only: [ :index, :create ], controller: "menu_items"
      end

      resources :menu_entries, only: [ :update, :destroy ], controller: "menu_items"

      resources :menu_items, only: [ :index, :show, :create, :update ]
    end
  end
end
