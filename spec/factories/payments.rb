# frozen_string_literal: true

FactoryBot.define do
  factory :payment do
    contract
    sequence(:description) { |n| "Pagamento #{n}" }
  end
end
