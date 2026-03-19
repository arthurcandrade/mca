# frozen_string_literal: true

class ParameterPolicy < ApplicationPolicy
  def index?
    admin?
  end

  def show?
    admin?
  end

  def create?
    admin?
  end

  def update?
    admin?
  end

  def destroy?
    admin?
  end

  def toggle_active?
    admin?
  end

  def reactivate?
    admin?
  end

  def deactivate?
    admin?
  end

  private

  def admin?
    user&.has_role?("admin") || user&.has_role?("manager")
  end

  class Scope < Scope
    def resolve
      scope.all
    end
  end
end
