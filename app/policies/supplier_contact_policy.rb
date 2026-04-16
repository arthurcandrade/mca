# frozen_string_literal: true

class SupplierContactPolicy < ApplicationPolicy
  def destroy?
    user.role?(:admin) || user.role?(:manager)
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      scope.all
    end
  end
end
