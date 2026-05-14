# frozen_string_literal: true

require "rails_helper"

RSpec.describe TeamMember, type: :model do
  describe "validations" do
    it "is valid with valid attributes" do
      expect(build(:team_member)).to be_valid
    end

    it "is invalid without a name" do
      member = build(:team_member, name: nil)
      expect(member).not_to be_valid
      expect(member.errors[:name]).to include("não pode ficar em branco")
    end

    it "is invalid without a registration" do
      member = build(:team_member, registration: nil)
      expect(member).not_to be_valid
      expect(member.errors[:registration]).to include("não pode ficar em branco")
    end

    it "is invalid without an email" do
      member = build(:team_member, email: nil)
      expect(member).not_to be_valid
      expect(member.errors[:email]).to include("não pode ficar em branco")
    end

    it "is invalid with a duplicate registration" do
      create(:team_member, registration: "1234567")
      member = build(:team_member, registration: "1234567")
      expect(member).not_to be_valid
      expect(member.errors[:registration]).to include("já está em uso")
    end

    it "is invalid with a duplicate email" do
      create(:team_member, email: "test@tjgo.jus.br")
      member = build(:team_member, email: "test@tjgo.jus.br")
      expect(member).not_to be_valid
      expect(member.errors[:email]).to include("já está em uso")
    end

    it { is_expected.to validate_length_of(:name).is_at_most(100) }
    it { is_expected.to validate_length_of(:registration).is_at_most(20) }
    it { is_expected.to validate_length_of(:email).is_at_most(100) }
  end

  describe "associations" do
    it "belongs to a job title" do
      assoc = described_class.reflect_on_association(:job_title)
      expect(assoc.macro).to eq :belongs_to
    end

    it "belongs to a department" do
      assoc = described_class.reflect_on_association(:department)
      expect(assoc.macro).to eq :belongs_to
    end

    it "has many management team members" do
      assoc = described_class.reflect_on_association(:management_team_members)
      expect(assoc.macro).to eq :has_many
    end

    it "has many planning team members" do
      assoc = described_class.reflect_on_association(:planning_team_members)
      expect(assoc.macro).to eq :has_many
    end
  end
end
