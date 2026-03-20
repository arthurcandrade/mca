# frozen_string_literal: true

FactoryBot.define do
  factory :planning_team_member do
    contract_plan
    team_member
    plan_role { PlanningTeamMember.plan_roles.keys.sample }
  end
end
