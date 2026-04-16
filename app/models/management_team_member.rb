# frozen_string_literal: true

class ManagementTeamMember < ApplicationRecord
  belongs_to :contract
  belongs_to :team_member
  belongs_to :contract_management_role

  validate :check_destroy_permission, if: :marked_for_destruction?

  def can_be_destroyed?
    new_record? || Current.user&.role?("manager") || Current.user&.role?("admin")
  end

  private

  def check_destroy_permission
    return if can_be_destroyed?

    errors.add(:base, I18n.t("activerecord.errors.messages.forbidden_team_member_destroy"))
  end
end
