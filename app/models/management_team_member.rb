# frozen_string_literal: true

class ManagementTeamMember < ApplicationRecord
  belongs_to :contract
  belongs_to :team_member
  belongs_to :contract_management_role
end
