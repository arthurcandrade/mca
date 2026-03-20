# frozen_string_literal: true

class UserPolicy < ApplicationPolicy
  def index?
    user.has_role?("manager") || user.has_role?("admin")
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      scope.all
    end
  end

  def create?
    user.has_role?("admin")
  end

  def update?
    user.has_role?("admin")
  end

  def activate?
    user.has_role?("admin")
  end

  def deactivate?
    user.has_role?("admin")
  end

  def reset_password?
    user.has_role?("admin")
  end
end
