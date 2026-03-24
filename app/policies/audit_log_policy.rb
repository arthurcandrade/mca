# frozen_string_literal: true

class AuditLogPolicy < ApplicationPolicy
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
    user&.role?("admin") || user&.role?("manager")
  end

  class Scope < Scope
    def resolve
      scope.all
    end
  end
end
