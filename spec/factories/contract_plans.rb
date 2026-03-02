FactoryBot.define do
  factory :contract_plan do
    pca_code { "123" }
    pca_year { "2026" }
    object_name { "Test Object" }
    process { "001" }
    contracting_area
    description { "Sample description" }
    justification { "Sample justification" }
    estimated_value { "9.99" }
    priority_level { 1 }
    estimated_date { "2026-03-02" }
    pendency_description { "None" }
    local_description { "Office" }
    contract_type
    registration_date { "2026-03-02" }
    contract_status
    contract_model
    plan_step
    financial_resource_type
  end
end
