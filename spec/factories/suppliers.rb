# frozen_string_literal: true

FactoryBot.define do
  factory :supplier do
    name { "Empresa Teste LTDA" }
    trade { "Empresa Teste" }
    sequence(:document_identifier) { |n| "11222333#{format('%06d', n)}" }
  end
end
