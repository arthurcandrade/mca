# frozen_string_literal: true

FactoryBot.define do
  factory :additive_term_type do
    sequence(:name) { |n| "Additive Term Type #{n}" }
    active { true }
  end
end
