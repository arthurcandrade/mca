# frozen_string_literal: true

class TeamMemberPolicy < ApplicationPolicy
  # NOTE: Up to Pundit v2.3.1, the inheritance was declared as
  # `Scope < Scope` rather than `Scope < ApplicationPolicy::Scope`.
  # In most cases the behavior will be identical, but if updating existing
  # code, beware of possible changes to the ancestors:
  # https://gist.github.com/Burgestrand/4b4bc22f31c8a95c425fc0e30d7ef1f5

  class Scope < ApplicationPolicy::Scope
    def resolve
      scope.all
    end
  end

  def index?
    manager_or_admin?
  end

  def show?
    manager_or_admin?
  end

  def select?
    true
  end

  def create?
    manager_or_admin?
  end

  def new?
    create?
  end

  def update?
    create?
  end

  def edit?
    update?
  end

  def activate?
    update?
  end

  def deactivate?
    update?
  end

  private

  def manager_or_admin?
    user.role?("manager") || user.role?("admin")
  end
end
