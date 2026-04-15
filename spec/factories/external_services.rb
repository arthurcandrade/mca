# frozen_string_literal: true

FactoryBot.define do
  factory :external_service do
    sequence(:name) { |n| "Servico #{n}" } # max 16 chars
    url { "https://example.com" }
    category { :other }
    active { true }
  end
end
