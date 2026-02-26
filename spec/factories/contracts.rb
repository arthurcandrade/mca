FactoryBot.define do
  factory :contract do
    supplier
    start_date { Date.current }
    end_date { Date.current + 1.year }
    contract_type { "Prestação de Serviços" }
    object_name { "Serviços de TI Especializados" }
    description { "Contrato para manutenção de servidores cloud e suporte de infraestrutura do sistema." }
    total_value { 10000.00 }
    process { "PROC2024001" }
    notice_number { "EDITAL001/2024" }
    limit_date { Date.current + 1.year }
    monthly_value { 1000.00 }
  end
end
