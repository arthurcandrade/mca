# frozen_string_literal: true

FactoryBot.define do
  factory :role do
    sequence(:name) { |n| "Role #{n}" }
    sequence(:slug) { |n| "role-#{n}" }

    trait :admin do
      name { "Admin" }
      slug { "admin" }
    end

    trait :manager do
      name { "Manager" }
      slug { "manager" }
    end

    trait :analyst do
      name { "Analyst" }
      slug { "analyst" }
    end
  end
end
