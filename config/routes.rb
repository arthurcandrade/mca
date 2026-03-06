Rails.application.routes.draw do
  get "parameters", to: "parameters#index"

  resources :contracting_areas, except: [ :show, :index, :destroy ] do
    member do
      patch :reactivate
      patch :deactivate
    end
  end
  resources :contract_types, except: [ :show, :index, :destroy ] do
    member do
      patch :reactivate
      patch :deactivate
    end
  end
  resources :contract_management_roles, except: [ :show, :index, :destroy ] do
    member do
      patch :reactivate
      patch :deactivate
    end
  end
  resources :job_titles, except: [ :show, :index, :destroy ] do
    member do
      patch :reactivate
      patch :deactivate
    end
  end
  resources :financial_resource_types, except: [ :show, :index, :destroy ] do
    member do
      patch :reactivate
      patch :deactivate
    end
  end

  root "suppliers#index"

  get "search_cnpj", to: "cnpjs#search"

  resources :contract_plans
  resources :contracts, only: [ :index ]

  resources :suppliers, except: [ :destroy ] do
    resources :contracts, except: [ :destroy ] do
      resources :payments do
        resources :invoices
        resource :commitment_note
      end
    end
    resources :supplier_contacts, only: [ :index, :new, :create, :edit, :update, :destroy ]
  end

  resources :commitment_notes

  get "up" => "rails/health#show", as: :rails_health_check

  match "*unmatched", to: "application#not_found", via: :all
end
