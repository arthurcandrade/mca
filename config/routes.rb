Rails.application.routes.draw do
  resources :team_members, except: [ :destroy ] do
    member do
      patch :activate
      patch :deactivate
    end
  end
  resources :users, only: [ :index, :create, :update ] do
    member do
      patch :activate
      patch :deactivate
      patch :reset_password
    end
  end

  devise_for :users

  resource :profile, only: [ :show, :edit, :update ]

  get "parameters", to: "parameters#index"
  resources :audit_logs, only: %i[index show] do
    collection do
      post :purge
    end
  end

  resources :departments, except: [ :show, :destroy ] do
    member { patch :toggle_active }
  end
  resources :contract_types, except: [ :show, :destroy ] do
    member { patch :toggle_active }
  end
  resources :contract_management_roles, except: [ :show, :destroy ] do
    member { patch :toggle_active }
  end
  resources :job_titles, except: [ :show, :destroy ] do
    member { patch :toggle_active }
  end
  resources :financial_resource_types, except: [ :show, :destroy ] do
    member { patch :toggle_active }
  end
  resources :external_services, except: [ :show, :destroy ] do
    member { patch :toggle_active }
  end

  get "sampa", to: "sampa#index"
  get "sampa/data", to: "sampa#data"

  root "contract_plans#index"

  get "search_cnpj", to: "cnpjs#search"

  resources :contract_plans do
    resources :simpatic_sessions, only: [ :create ], module: :contract_plans
  end
  resources :contracts, only: [ :index ] do
    resources :payments, only: [ :index ], controller: "payments"
  end
  resources :payments, only: [ :index ]

  resources :suppliers, except: [ :destroy ] do
    resources :contracts, except: [ :destroy ] do
      resources :payments do
        resources :invoices, except: %i[index show]
        resource :commitment_note
      end
    end
    resources :supplier_contacts, only: [ :index, :new, :create, :edit, :update, :destroy ]
  end

  resources :commitment_notes

  get "up" => "rails/health#show", as: :rails_health_check

  match "*unmatched", to: "application#not_found", via: :all
end
