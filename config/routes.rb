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

  resources :departments, except: [ :show, :destroy ] do
    member do
      patch :reactivate
      patch :deactivate
    end
  end
  resources :contract_types, except: [ :show, :destroy ] do
    member do
      patch :reactivate
      patch :deactivate
    end
  end
  resources :contract_management_roles, except: [ :show, :destroy ] do
    member do
      patch :reactivate
      patch :deactivate
    end
  end
  resources :job_titles, except: [ :show, :destroy ] do
    member do
      patch :reactivate
      patch :deactivate
    end
  end
  resources :financial_resource_types, except: [ :show, :destroy ] do
    member do
      patch :reactivate
      patch :deactivate
    end
  end

  root "suppliers#index"

  get "search_cnpj", to: "cnpjs#search"

  resources :contract_plans
  resources :contracts, only: [ :index ]
  resources :payments, only: [ :index ]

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
