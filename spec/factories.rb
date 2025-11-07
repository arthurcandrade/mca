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
    invoice_number { 12345 }
    start_date { Date.current }
    end_date { Date.current + 1.month }
    paid_value { 1000.00 }
  end

  factory :commitment_note do
    source_number { "FONTE001" }
    action_identifier { "ACAO123" }
    document_number { "DOC456789" }
    reference { "REF001" }
    compressed_allocation { "DOTACAO123" }
    commited_value { 1000.00 }
    expense_nature { "NATUREZA001" }
  end
end
