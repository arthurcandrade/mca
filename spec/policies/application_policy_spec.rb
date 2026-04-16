# frozen_string_literal: true

require "rails_helper"

RSpec.describe ApplicationPolicy do
  let(:users) do
    {
      analyst: create(:user).tap { |u| u.roles << create(:role, :analyst) },
      manager: create(:user).tap { |u| u.roles << create(:role, :manager) },
      admin: create(:user).tap { |u| u.roles << create(:role, :admin) }
    }
  end

  let(:record) { instance_double(Object) }

  describe "Analyst User" do
    let(:policy) { described_class.new(users[:analyst], record) }

    it { expect(policy.index?).to be true }
    it { expect(policy.show?).to be true }
    it { expect(policy.new?).to be true }
    it { expect(policy.create?).to be true }
    it { expect(policy.edit?).to be true }
    it { expect(policy.update?).to be true }

    it "forbids destroy" do
      expect(policy.destroy?).to be false
    end
  end

  describe "Manager User" do
    let(:policy) { described_class.new(users[:manager], record) }

    it "permits most actions" do
      expect(policy.index?).to be true
      expect(policy.show?).to be true
    end

    it "forbids destroy" do
      expect(policy.destroy?).to be false
    end
  end

  describe "Admin User" do
    let(:policy) { described_class.new(users[:admin], record) }

    it "permits destroy" do
      expect(policy.destroy?).to be true
    end
  end
end
