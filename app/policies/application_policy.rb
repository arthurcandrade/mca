# frozen_string_literal: true

class ApplicationPolicy
  attr_reader :user, :record

  def initialize(user, record)
    @user = user
    @record = record
  end

  def index?
    true
  end

  def show?
    true
  end

  def create?
    user.roles.any?
  end

  def new?
    create?
  end

  def update?
    user.roles.any?
  end

  def edit?
    update?
  end

  def destroy?
    user&.has_role?("manager") || user&.has_role?("admin")
  end

  class Scope
    def initialize(user, scope)
      @user = user
      @scope = scope
    end

    def resolve
      raise NoMethodError, "You must define #resolve in #{self.class}"
    end

    private

    attr_reader :user, :scope
  end
end
