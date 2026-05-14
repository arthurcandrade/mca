# frozen_string_literal: true

require "rails_helper"

RSpec.describe PaymentPolicy, type: :policy do
  subject(:policy) { described_class.new(user, payment) }

  let(:payment) { build(:payment) }

  context "when user has no roles" do
    let(:user) { create(:user) }

    it "permits index but forbids mutations", :aggregate_failures do
      expect(policy.index?).to be true
      expect(policy.create?).to be false
      expect(policy.update?).to be false
      expect(policy.destroy?).to be false
    end
  end

  context "when user is an analyst" do
    let(:user) { create(:user).tap { |u| u.roles << create(:role, slug: "analyst") } }

    it "permits creation but forbids destruction", :aggregate_failures do
      expect(policy.index?).to be true
      expect(policy.create?).to be true
      expect(policy.update?).to be true
      expect(policy.destroy?).to be false
    end
  end

  context "when user is a manager" do
    let(:user) { create(:user).tap { |u| u.roles << create(:role, slug: "manager") } }

    it "permits creation but forbids destruction", :aggregate_failures do
      expect(policy.index?).to be true
      expect(policy.create?).to be true
      expect(policy.update?).to be true
      expect(policy.destroy?).to be false
    end
  end

  context "when user is an admin" do
    let(:user) { create(:user).tap { |u| u.roles << create(:role, slug: "admin") } }

    it "permits everything", :aggregate_failures do
      expect(policy.index?).to be true
      expect(policy.create?).to be true
      expect(policy.update?).to be true
      expect(policy.destroy?).to be true
    end
  end
end
