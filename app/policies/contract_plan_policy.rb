# frozen_string_literal: true

class ContractPlanPolicy < ApplicationPolicy
  def open_in_simpatic?
    user&.role?(:admin) || user&.role?(:manager) || user&.role?(:analyst)
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      scope.all
    end
  end
end
