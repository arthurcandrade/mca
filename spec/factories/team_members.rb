# frozen_string_literal: true

FactoryBot.define do
  factory :team_member do
    sequence(:name) { |n| "Colaborador #{n}" }
    sequence(:registration) { |n| "MATR-#{n}" }
    sequence(:email) { |n| "colaborador#{n}@tjgo.jus.br" }
    job_title
    department
  end
end
