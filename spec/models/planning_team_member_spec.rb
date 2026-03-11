require 'rails_helper'

RSpec.describe PlanningTeamMember, type: :model do
  describe "validations" do
    it "is valid with valid attributes" do
      expect(build(:planning_team_member)).to be_valid
    end

    it "is invalid without a plan_role" do
      member = build(:planning_team_member, plan_role: nil)
      expect(member).not_to be_valid
    end
  end

  describe "associations" do
    it "belongs to a contract plan" do
      assoc = described_class.reflect_on_association(:contract_plan)
      expect(assoc.macro).to eq :belongs_to
    end

    it "belongs to a team member" do
      assoc = described_class.reflect_on_association(:team_member)
      expect(assoc.macro).to eq :belongs_to
    end
  end

  describe "enums" do
    it "defines correct plan_roles enum" do
      expect(PlanningTeamMember.plan_roles.keys).to contain_exactly('requisitante', 'tecnico', 'administrativo')
    end
  end
end
