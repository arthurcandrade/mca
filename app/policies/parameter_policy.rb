# frozen_string_literal: true

class ParameterPolicy < ApplicationPolicy
  def index?
    user&.has_role?("manager") || user&.has_role?("admin")
  end

  def show?
    user&.has_role?("manager") || user&.has_role?("admin")
  end

  def create?
    user&.has_role?("manager") || user&.has_role?("admin")
  end

  def update?
    user&.has_role?("manager") || user&.has_role?("admin")
  end

  def destroy?
    user&.has_role?("manager") || user&.has_role?("admin")
  end

  def reactivate?
    update?
  end

  def deactivate?
    update?
  end

  class Scope < Scope
    def resolve
      scope.all
    end
  end
end
