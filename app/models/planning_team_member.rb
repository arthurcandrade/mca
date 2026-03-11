class PlanningTeamMember < ApplicationRecord
  belongs_to :contract_plan
  belongs_to :team_member

  enum :plan_role, { requisitante: 1, tecnico: 2, administrativo: 3 }
  validates :plan_role, presence: true
end
