FactoryBot.define do
  factory :contracting_area do
    sequence(:name) { |n| "Contracting Area #{n}" }
    active { false }
  end
end
