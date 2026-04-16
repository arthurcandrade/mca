# frozen_string_literal: true

require "rails_helper"

RSpec.describe InvoicePolicy do
  subject(:policy) { described_class }

  let(:admin) { create(:user) }
  let(:manager) { create(:user) }
  let(:analyst) { create(:user) }
  let(:invoice) { build_stubbed(:invoice) }

  before do
    create(:assignment, user: admin, role: create(:role, slug: "admin"))
    create(:assignment, user: manager, role: create(:role, slug: "manager"))
    create(:assignment, user: analyst, role: create(:role, slug: "analyst"))
  end

  describe "destroy?" do
    it "permits admin and manager" do
      expect(policy.new(admin, invoice).destroy?).to be true
      expect(policy.new(manager, invoice).destroy?).to be true
    end

    it "denies analyst" do
      expect(policy.new(analyst, invoice).destroy?).to be false
    end
  end
end
