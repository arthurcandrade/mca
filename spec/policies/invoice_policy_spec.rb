# frozen_string_literal: true

require "rails_helper"

RSpec.describe InvoicePolicy do
  subject(:policy) { described_class }

  let(:admin) { create(:user) }
  let(:manager) { create(:user) }
  let(:analyst) { create(:user) }
  let(:guest) { create(:user) }
  let(:invoice) { build_stubbed(:invoice) }

  before do
    create(:assignment, user: admin, role: create(:role, slug: "admin"))
    create(:assignment, user: manager, role: create(:role, slug: "manager"))
    create(:assignment, user: analyst, role: create(:role, slug: "analyst"))
  end

  describe "destruction" do
    it "permits admin and manager", :aggregate_failures do
      expect(policy.new(admin, invoice).destroy?).to be true
      expect(policy.new(manager, invoice).destroy?).to be true
    end

    it "denies analyst and guest", :aggregate_failures do
      expect(policy.new(analyst, invoice).destroy?).to be false
      expect(policy.new(guest, invoice).destroy?).to be false
    end
  end

  describe "other actions (inherited)" do
    it "permits any role", :aggregate_failures do
      [ admin, manager, analyst ].each do |user|
        expect(policy.new(user, invoice).index?).to be true
        expect(policy.new(user, invoice).show?).to be true
        expect(policy.new(user, invoice).create?).to be true
        expect(policy.new(user, invoice).update?).to be true
      end
    end
  end
end
