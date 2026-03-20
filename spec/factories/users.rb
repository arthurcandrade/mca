# frozen_string_literal: true

FactoryBot.define do
  factory :user do
    sequence(:name) { |n| "User #{n}" }
    sequence(:registration) { |n| "REG#{n}" }
    sequence(:email) { |n| "user#{n}@tjgo.jus.br" }
    password { "password123" }
    password_confirmation { "password123" }
  end
end
