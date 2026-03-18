FactoryBot.define do
  factory :payment do
    contract
    sequence(:description) { |n| "Pagamento #{n}" }
  end
end
