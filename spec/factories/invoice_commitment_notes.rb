# frozen_string_literal: true

FactoryBot.define do
  factory :invoice_commitment_note do
    invoice
    commitment_note { association :commitment_note, contract: invoice.payment.contract }
    used_value { 100.00 }
  end
end
