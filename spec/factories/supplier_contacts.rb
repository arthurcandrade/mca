# frozen_string_literal: true

FactoryBot.define do
  factory :supplier_contact do
    supplier
    name { "João da Silva" }
    email_address { "joao@empresa.com" }
    phone_number { "(11) 99999-9999" }
    position { "Gerente Comercial" }
  end
end
