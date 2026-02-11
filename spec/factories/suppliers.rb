FactoryBot.define do
  factory :supplier do
    name { "Empresa Teste LTDA" }
    trade { "Empresa Teste" }
    sequence(:document_identifier) { |n| "11222333#{sprintf('%06d', n)}" }
  end
end
