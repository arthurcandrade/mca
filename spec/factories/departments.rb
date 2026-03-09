FactoryBot.define do
  factory :department do
    sequence(:name) { |n| "Department #{n}" }
    active { false }
  end
end
