# frozen_string_literal: true

require "rails_helper"

RSpec.describe ManagementTeamMember, type: :model do
  describe "validations" do
    it "is valid with valid attributes" do
      expect(build(:management_team_member)).to be_valid
    end

    describe "destroy permission" do
      let(:admin) { create(:user) }
      let(:analyst) { create(:user) }
      let(:mtm) { create(:management_team_member) }

      before do
        create(:assignment, user: admin, role: create(:role, slug: "admin"))
        create(:assignment, user: analyst, role: create(:role, slug: "analyst"))
      end

      it "allows destruction by admin" do
        Current.user = admin
        mtm.mark_for_destruction
        expect(mtm).to be_valid
      end

      it "disallows destruction by analyst" do
        Current.user = analyst
        mtm.mark_for_destruction
        expect(mtm).not_to be_valid
        expect(mtm.errors[:base]).to include(I18n.t("activerecord.errors.messages.forbidden_team_member_destroy"))
      end
    end
  end

  describe "associations" do
    it "belongs to a contract" do
      assoc = described_class.reflect_on_association(:contract)
      expect(assoc.macro).to eq :belongs_to
    end

    it "belongs to a team member" do
      assoc = described_class.reflect_on_association(:team_member)
      expect(assoc.macro).to eq :belongs_to
    end

    it "belongs to a contract management role" do
      assoc = described_class.reflect_on_association(:contract_management_role)
      expect(assoc.macro).to eq :belongs_to
    end
  end
end
