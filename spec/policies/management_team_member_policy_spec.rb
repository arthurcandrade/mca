# frozen_string_literal: true

require "rails_helper"

RSpec.describe ManagementTeamMemberPolicy do
  subject(:policy) { described_class }

  let(:admin) { create(:user) }
  let(:manager) { create(:user) }
  let(:analyst) { create(:user) }
  let(:guest) { create(:user) }
  let(:record) { build_stubbed(:management_team_member) }

  before do
    create(:assignment, user: admin, role: create(:role, slug: "admin"))
    create(:assignment, user: manager, role: create(:role, slug: "manager"))
    create(:assignment, user: analyst, role: create(:role, slug: "analyst"))
  end

  describe "destruction" do
    it "permits admin and manager", :aggregate_failures do
      expect(policy.new(admin, record).destroy?).to be true
      expect(policy.new(manager, record).destroy?).to be true
    end

    it "denies analyst and guest", :aggregate_failures do
      expect(policy.new(analyst, record).destroy?).to be false
      expect(policy.new(guest, record).destroy?).to be false
    end
  end

  describe "mutations" do
    it "permits any role", :aggregate_failures do
      [ admin, manager, analyst ].each do |user|
        expect(policy.new(user, record).create?).to be true
        expect(policy.new(user, record).update?).to be true
      end
    end
  end
end
