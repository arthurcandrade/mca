# frozen_string_literal: true

FactoryBot.define do
  factory :financial_resource_type do
    sequence(:name) { |n| "Financial Resource Type #{n}" }
    active { false }
  end
end
