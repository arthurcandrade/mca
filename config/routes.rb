Rails.application.routes.draw do
  get "parameters", to: "parameters#index"

  resources :contracting_areas, except: [ :show, :index, :destroy ]
  resources :contract_types, except: [ :show, :index, :destroy ]
  resources :contract_management_roles, except: [ :show, :index, :destroy ]
  resources :job_titles, except: [ :show, :index, :destroy ]
  resources :contract_statuses, except: [ :show, :index, :destroy ]
  resources :contract_models, except: [ :show, :index, :destroy ]
  resources :plan_steps, except: [ :show, :index, :destroy ]
  resources :financial_resource_types, except: [ :show, :index, :destroy ]

  root "suppliers#index"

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
