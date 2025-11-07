FactoryBot.define do
  factory :supplier do
    name { "Empresa Teste LTDA" }
    trade { "Empresa Teste" }
    document_identifier { "11222333000181" }
  end

  factory :contract do
    supplier
    start_date { Date.current }
    end_date { Date.current + 1.year }
    contract_type { "Prestação de Serviços" }
    object_name { "Serviços de TI" }
    total_value { 10000.00 }
    process { "PROC2024001" }
    notice_number { "EDITAL001/2024" }
    limit_date { Date.current + 1.year }
    monthly_value { 1000.00 }
  end

  factory :payment do
    contract
    commitment_note
  end

  factory :invoice do
    payment
    sequence(:invoice_number) { |n| 12345 + n }
    start_date { Date.current }
    end_date { Date.current + 1.month }
    paid_value { 1000.00 }
  end

  factory :commitment_note do
    sequence(:source_number) { |n| "FONTE#{sprintf('%03d', n)}" }
    sequence(:action_identifier) { |n| "ACAO#{sprintf('%03d', n)}" }
    sequence(:document_number) { |n| "DOC#{sprintf('%06d', n)}" }
    sequence(:reference) { |n| "REF#{sprintf('%03d', n)}" }
    sequence(:compressed_allocation) { |n| "DOTACAO#{sprintf('%03d', n)}" }
    commited_value { 1000.00 }
    sequence(:expense_nature) { |n| "NATUREZA#{sprintf('%03d', n)}" }
  end
end
