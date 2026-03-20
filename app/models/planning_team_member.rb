# frozen_string_literal: true

class PlanningTeamMember < ApplicationRecord
  belongs_to :contract_plan
  belongs_to :team_member

  enum :plan_role, { requisitante: 1, tecnico: 2, administrativo: 3 }
  validates :plan_role, presence: true
  validates :team_member_id, uniqueness: { scope: :contract_plan_id, message: "já está cadastrado neste plano" }
  validate :check_nested_uniqueness_in_memory

  private

  def check_nested_uniqueness_in_memory
    return unless contract_plan && team_member_id.present?

    siblings = contract_plan.planning_team_members.reject(&:marked_for_destruction?)
    occurrences = siblings.count { |ptm| ptm.team_member_id == team_member_id }

    return unless occurrences > 1

    errors.add(:team_member_id, :already_added)
  end
end
