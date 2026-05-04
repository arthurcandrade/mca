# frozen_string_literal: true

FactoryBot.define do
  factory :contract_plan do
    pca_code { "123" }
    pca_year { "2026" }
    object_name { "Test Object" }
    process { "001" }
    department
    description { "Sample description" }
    justification { "Sample justification" }
    estimated_value { 9.99 }
    priority_level { 1 }
    estimated_date { "2026-03-02" }
    loa_reference { "Lei Orçamentária Anual № 24.019, de 06 de janeiro de 2026." }
    pendency_description { "None" }
    local_description { "Office" }
    contract_type
    registration_date { "2026-03-02" }
    financial_resource_type { "custeio" }
  end
end
