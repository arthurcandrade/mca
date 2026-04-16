# frozen_string_literal: true

class InvoicePolicy < ApplicationPolicy
  def destroy?
    user.role?("manager") || user.role?("admin")
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      scope.all
    end
  end
end
