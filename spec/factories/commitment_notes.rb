# frozen_string_literal: true

FactoryBot.define do
  factory :commitment_note do
    sequence(:source_number) { |n| "FONTE#{format('%03d', n)}" }
    sequence(:action_identifier) { |n| "ACAO#{format('%03d', n)}" }
    sequence(:document_number) { |n| "DOC#{format('%06d', n)}" }
    sequence(:reference) { |n| "REF#{format('%03d', n)}" }
    sequence(:compressed_allocation) { |n| "DOTACAO#{format('%03d', n)}" }
    commited_value { 1000.00 }
    sequence(:expense_nature) { |n| "NATUREZA#{format('%03d', n)}" }
    sequence(:nature_description) { |n| "Descrição da Natureza #{n}" }
    process { "PROC#{rand(1000..9999)}" } # Added based on validation requirements
    financial_resource_type { "custeio" }
    contract
  end
end
