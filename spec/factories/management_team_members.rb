# frozen_string_literal: true

FactoryBot.define do
  factory :management_team_member do
    contract
    team_member
    contract_management_role
  end
end
