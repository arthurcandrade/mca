require 'rails_helper'

RSpec.describe ApplicationPolicy do
  let(:analyst_role) { create(:role, slug: 'analyst') }
  let(:manager_role) { create(:role, slug: 'manager') }
  let(:admin_role) { create(:role, slug: 'admin') }

  let(:analyst) { create(:user).tap { |u| u.roles << analyst_role } }
  let(:manager) { create(:user).tap { |u| u.roles << manager_role } }
  let(:admin) { create(:user).tap { |u| u.roles << admin_role } }

  let(:record) { double('Record') }

  describe 'Analyst User' do
    let(:policy) { described_class.new(analyst, record) }

    it "permits basic actions" do
      expect(policy.index?).to be true
      expect(policy.show?).to be true
      expect(policy.new?).to be true
      expect(policy.create?).to be true
      expect(policy.edit?).to be true
      expect(policy.update?).to be true
    end

    it "forbids destroy" do
      expect(policy.destroy?).to be false
    end
  end

  describe 'Manager User' do
    let(:policy) { described_class.new(manager, record) }

    it "permits all actions" do
      expect(policy.destroy?).to be true
    end
  end

  describe 'Admin User' do
    let(:policy) { described_class.new(admin, record) }

    it "permits all actions" do
      expect(policy.destroy?).to be true
    end
  end
end

RSpec.describe ParameterPolicy do
  let(:analyst_role) { create(:role, slug: 'analyst') }
  let(:manager_role) { create(:role, slug: 'manager') }
  let(:admin_role) { create(:role, slug: 'admin') }

  let(:analyst) { create(:user).tap { |u| u.roles << analyst_role } }
  let(:manager) { create(:user).tap { |u| u.roles << manager_role } }
  let(:admin) { create(:user).tap { |u| u.roles << admin_role } }

  let(:record) { :parameter }

  describe 'Analyst User' do
    let(:policy) { described_class.new(analyst, record) }

    it "forbids all actions" do
      expect(policy.index?).to be false
      expect(policy.show?).to be false
      expect(policy.new?).to be false
      expect(policy.create?).to be false
      expect(policy.edit?).to be false
      expect(policy.update?).to be false
      expect(policy.destroy?).to be false
    end
  end

  describe 'Manager User' do
    let(:policy) { described_class.new(manager, record) }

    it "permits all actions" do
      expect(policy.index?).to be true
      expect(policy.show?).to be true
      expect(policy.destroy?).to be true
    end
  end

  describe 'Admin User' do
    let(:policy) { described_class.new(admin, record) }

    it "permits all actions" do
      expect(policy.index?).to be true
      expect(policy.show?).to be true
      expect(policy.destroy?).to be true
    end
  end
end
