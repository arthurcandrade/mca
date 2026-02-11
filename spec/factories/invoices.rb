FactoryBot.define do
  factory :invoice do
    payment
    sequence(:invoice_number) { |n| 12345 + n }
    start_date { Date.current }
    end_date { Date.current + 1.month }
    paid_value { 1000.00 }
    reference_month { "01/2024" }
  end
end
