# frozen_string_literal: true

require "rails_helper"

RSpec.describe TeamMemberPolicy do
  subject(:policy) { described_class }

  let(:admin) { create(:user) }
  let(:manager) { create(:user) }
  let(:analyst) { create(:user) }
  let(:guest) { create(:user) }
  let(:team_member) { build_stubbed(:team_member) }

  before do
    create(:assignment, user: admin, role: create(:role, slug: "admin"))
    create(:assignment, user: manager, role: create(:role, slug: "manager"))
    create(:assignment, user: analyst, role: create(:role, slug: "analyst"))
  end

  describe "index? and show?" do
    it "permits admin and manager", :aggregate_failures do
      expect(policy.new(admin, TeamMember).index?).to be true
      expect(policy.new(manager, TeamMember).index?).to be true
      expect(policy.new(admin, team_member).show?).to be true
      expect(policy.new(manager, team_member).show?).to be true
    end

    it "denies analyst and guest", :aggregate_failures do
      expect(policy.new(analyst, TeamMember).index?).to be false
      expect(policy.new(guest, TeamMember).index?).to be false
      expect(policy.new(analyst, team_member).show?).to be false
      expect(policy.new(guest, team_member).show?).to be false
    end
  end

  describe "select?" do
    it "permits everyone", :aggregate_failures do
      expect(policy.new(admin, TeamMember).select?).to be true
      expect(policy.new(manager, TeamMember).select?).to be true
      expect(policy.new(analyst, TeamMember).select?).to be true
      expect(policy.new(guest, TeamMember).select?).to be true
    end
  end

  describe "modifications" do
    it "permits admin and manager", :aggregate_failures do
      %i[create? update? activate? deactivate?].each do |action|
        expect(policy.new(admin, team_member).send(action)).to be true
        expect(policy.new(manager, team_member).send(action)).to be true
      end
    end

    it "denies analyst and guest", :aggregate_failures do
      %i[create? update? activate? deactivate?].each do |action|
        expect(policy.new(analyst, team_member).send(action)).to be false
        expect(policy.new(guest, team_member).send(action)).to be false
      end
    end
  end
end
