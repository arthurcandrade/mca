# frozen_string_literal: true

FactoryBot.define do
  factory :job_title do
    sequence(:name) { |n| "Job Title #{n}" }
    active { false }
  end
end
