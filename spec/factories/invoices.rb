# frozen_string_literal: true

FactoryBot.define do
  factory :invoice do
    payment
    sequence(:identification) { |n| "NF-e #{12_345 + n}" }
    start_date { Date.current }
    end_date { Date.current + 1.month }
    reference_month { :janeiro }
  end
end
