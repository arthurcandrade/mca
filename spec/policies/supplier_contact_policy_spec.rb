# frozen_string_literal: true

require "rails_helper"

RSpec.describe SupplierContactPolicy do
  subject(:policy) { described_class }

  let(:admin) { create(:user) }
  let(:manager) { create(:user) }
  let(:analyst) { create(:user) }
  let(:guest) { create(:user) }
  let(:supplier_contact) { build_stubbed(:supplier_contact) }

  before do
    create(:assignment, user: admin, role: create(:role, slug: "admin"))
    create(:assignment, user: manager, role: create(:role, slug: "manager"))
    create(:assignment, user: analyst, role: create(:role, slug: "analyst"))
  end

  describe "destruction" do
    it "permits admin and manager", :aggregate_failures do
      expect(policy.new(admin, supplier_contact).destroy?).to be true
      expect(policy.new(manager, supplier_contact).destroy?).to be true
    end

    it "denies analyst and guest", :aggregate_failures do
      expect(policy.new(analyst, supplier_contact).destroy?).to be false
      expect(policy.new(guest, supplier_contact).destroy?).to be false
    end
  end

  describe "basic actions" do
    it "permits any role", :aggregate_failures do
      [ admin, manager, analyst ].each do |user|
        expect(policy.new(user, supplier_contact).index?).to be true
        expect(policy.new(user, supplier_contact).create?).to be true
        expect(policy.new(user, supplier_contact).update?).to be true
      end
    end
  end
end
