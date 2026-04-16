# frozen_string_literal: true

class UserPolicy < ApplicationPolicy
  class Scope < ApplicationPolicy::Scope
    def resolve
      scope.all
    end
  end

  def index?
    manager_or_admin?
  end

  def create?
    admin?
  end

  def update?
    admin?
  end

  def activate?
    admin?
  end

  def deactivate?
    admin?
  end

  def reset_password?
    admin?
  end

  private

  def manager_or_admin?
    user.role?("manager") || user.role?("admin")
  end

  def admin?
    user.role?("admin")
  end
end
