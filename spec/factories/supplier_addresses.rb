# frozen_string_literal: true

FactoryBot.define do
  factory :supplier_address do
    supplier
    postal_code { "12345678" }
    street_address { "Rua das Flores" }
    district { "Centro" }
    city { "Brasília" }
    state { "DF" }
    complement { "Sala 101" }
  end
end
