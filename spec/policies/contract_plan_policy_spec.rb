# frozen_string_literal: true

require "rails_helper"

RSpec.describe ContractPlanPolicy do
  let(:admin) { create(:user) }
  let(:manager) { create(:user) }
  let(:analyst) { create(:user) }
  let(:guest) { create(:user) }
  let(:record) { ContractPlan }

  before do
    create(:assignment, user: admin, role: create(:role, slug: "admin"))
    create(:assignment, user: manager, role: create(:role, slug: "manager"))
    create(:assignment, user: analyst, role: create(:role, slug: "analyst"))
  end

  describe "open_in_simpatic?" do
    it "permits admin, manager, and analyst, but denies guest", :aggregate_failures do
      expect(described_class.new(admin, record).open_in_simpatic?).to be true
      expect(described_class.new(manager, record).open_in_simpatic?).to be true
      expect(described_class.new(analyst, record).open_in_simpatic?).to be true
      expect(described_class.new(guest, record).open_in_simpatic?).to be false
    end
  end
end
