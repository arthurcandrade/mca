# frozen_string_literal: true

require "rails_helper"

RSpec.describe ParameterPolicy do
  let(:users) do
    {
      analyst: create(:user).tap { |u| u.roles << create(:role, :analyst) },
      manager: create(:user).tap { |u| u.roles << create(:role, :manager) },
      admin: create(:user).tap { |u| u.roles << create(:role, :admin) }
    }
  end

  let(:record) { :parameter }

  describe "Analyst User" do
    let(:policy) { described_class.new(users[:analyst], record) }

    it "forbids all actions" do
      expect(policy).to(satisfy do |p|
        !p.index? && !p.show? && !p.new? && !p.create? && !p.edit? && !p.update? && !p.destroy?
      end)
    end
  end

  describe "Manager User" do
    let(:policy) { described_class.new(users[:manager], record) }

    it "permits all actions" do
      expect(policy.index?).to be true
      expect(policy.show?).to be true
      expect(policy.destroy?).to be true
    end
  end

  describe "Admin User" do
    let(:policy) { described_class.new(users[:admin], record) }

    it "permits all actions" do
      expect(policy.index?).to be true
      expect(policy.show?).to be true
      expect(policy.destroy?).to be true
    end
  end
end
