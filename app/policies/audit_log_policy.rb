# frozen_string_literal: true

class AuditLogPolicy < ApplicationPolicy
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

  def purge?
    admin?
  end

  private

  def admin?
    user&.role?("admin")
  end
end
