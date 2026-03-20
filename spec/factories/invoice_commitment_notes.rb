# frozen_string_literal: true

FactoryBot.define do
  factory :invoice_commitment_note do
    invoice
    commitment_note
    used_value { 100.00 }
  end
end
