# frozen_string_literal: true

class UserPolicy < ApplicationPolicy
  def index?
    user.role?("manager") || user.role?("admin")
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      scope.all
    end
  end

  def create?
    user.role?("admin")
  end

  def update?
    user.role?("admin")
  end

  def activate?
    user.role?("admin")
  end

  def deactivate?
    user.role?("admin")
  end

  def reset_password?
    user.role?("admin")
  end
end
