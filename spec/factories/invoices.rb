# frozen_string_literal: true

FactoryBot.define do
  factory :invoice do
    payment
    sequence(:identification) { |n| "NF-e #{12_345 + n}" }
    due_date { 1.month.from_now }
    status { :pending }
  end
end
