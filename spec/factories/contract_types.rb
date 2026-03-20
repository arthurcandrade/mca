# frozen_string_literal: true

FactoryBot.define do
  factory :contract_type do
    sequence(:name) { |n| "Contract Type #{n}" }
    active { false }
  end
end
