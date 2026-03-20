# frozen_string_literal: true

require "rails_helper"

RSpec.describe PlanningTeamMember, type: :model do
  describe "validations" do
    it "is valid with valid attributes" do
      expect(build(:planning_team_member)).to be_valid
    end

    it "is invalid without a plan_role" do
      member = build(:planning_team_member, plan_role: nil)
      expect(member).not_to be_valid
    end

    it "validates uniqueness of team_member_id scoped to contract_plan_id" do
      existing = create(:planning_team_member)
      duplicate = build(:planning_team_member, contract_plan: existing.contract_plan,
                                               team_member: existing.team_member, plan_role: "tecnico")

      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:team_member_id]).to include("já está cadastrado neste plano")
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
      expect(described_class.plan_roles.keys).to contain_exactly("requisitante", "tecnico", "administrativo")
    end
  end
end
