# frozen_string_literal: true

FactoryBot.define do
  factory :contract_management_role do
    sequence(:name) { |n| "Contract Management Role #{n}" }
    active { false }
  end
end
