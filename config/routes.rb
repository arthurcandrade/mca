Rails.application.routes.draw do
  get "parameters", to: "parameters#index"
  resources :payment_types, except: [ :show, :index, :destroy ]
  resources :contracting_areas, except: [ :show, :index, :destroy ]
  resources :contract_types, except: [ :show, :index, :destroy ]
  resources :contract_management_roles, except: [ :show, :index, :destroy ]
  resources :job_titles, except: [ :show, :index, :destroy ]
  root "suppliers#index"

  resources :suppliers, except: [ :destroy ] do
    resources :contracts do
      resources :payments do
        resources :invoices
        resource :commitment_note
      end
    end
      resources :supplier_contacts, only: [ :index, :new, :create, :edit, :update, :destroy ]
    end

  resources :commitment_notes

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
end
