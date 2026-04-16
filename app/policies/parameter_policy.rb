# frozen_string_literal: true

class ParameterPolicy < ApplicationPolicy
  class Scope < ApplicationPolicy::Scope
    def resolve
      scope.all
    end
  end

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
    update?
  end

  def reactivate?
    update?
  end

  def deactivate?
    update?
  end

  private

  def admin?
    user&.role?("admin")
  end
end
