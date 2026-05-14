# frozen_string_literal: true

class PaymentPolicy < ApplicationPolicy
  class Scope < ApplicationPolicy::Scope
    def resolve
      scope.all
    end
  end

  def index?
    true
  end

  def create?
    user.role?("analyst") || user.role?("manager") || user.role?("admin")
  end

  def update?
    create?
  end

  def destroy?
    user.role?("admin")
  end
end
