# frozen_string_literal: true

require "rails_helper"

RSpec.describe ManagementTeamMember, type: :model do
  describe "validations" do
    it "is valid with valid attributes" do
      expect(build(:management_team_member)).to be_valid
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
