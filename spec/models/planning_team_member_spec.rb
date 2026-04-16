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

    describe "destroy permission" do
      let(:admin) { create(:user) }
      let(:analyst) { create(:user) }
      let(:ptm) { create(:planning_team_member) }

      before do
        create(:assignment, user: admin, role: create(:role, slug: "admin"))
        create(:assignment, user: analyst, role: create(:role, slug: "analyst"))
      end

      it "allows destruction by admin" do
        Current.user = admin
        ptm.mark_for_destruction
        expect(ptm).to be_valid
      end

      it "disallows destruction by analyst" do
        Current.user = analyst
        ptm.mark_for_destruction
        expect(ptm).not_to be_valid
        expect(ptm.errors[:base]).to include(I18n.t("activerecord.errors.messages.forbidden_team_member_destroy"))
      end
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
