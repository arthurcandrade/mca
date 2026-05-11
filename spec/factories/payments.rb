# frozen_string_literal: true

FactoryBot.define do
  factory :payment do
    contract
    sequence(:description) { |n| "Pagamento #{n}" }
    start_date { Date.current }
    end_date { Date.current + 1.month }
    reference_month { :janeiro }
  end
end
