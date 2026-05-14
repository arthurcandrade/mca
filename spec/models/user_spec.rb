# frozen_string_literal: true

require "rails_helper"

RSpec.describe User, type: :model do
  describe "associations" do
    it { is_expected.to have_many(:assignments).dependent(:destroy) }
    it { is_expected.to have_many(:roles).through(:assignments) }
  end

  describe "validations" do
    subject { build(:user, email: "unique@tjgo.jus.br") }

    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:registration) }
    it { is_expected.to validate_presence_of(:email) }

    it { is_expected.to validate_uniqueness_of(:registration) }
    it { is_expected.to validate_uniqueness_of(:email).case_insensitive }
    it { is_expected.to validate_length_of(:name).is_at_most(100) }
    it { is_expected.to validate_length_of(:registration).is_at_most(16) }

    it "is valid with a @tjgo.jus.br email" do
      user = build(:user, email: "valid.user@tjgo.jus.br")
      expect(user).to be_valid
    end

    it "is invalid with a malformed email" do
      user = build(:user, email: "invalid_email")
      expect(user).not_to be_valid
      expect(user.errors[:email]).to include("deve ser um e-mail válido")
    end
  end

  describe "#role?" do
    let(:user) { create(:user) }
    let(:role) { create(:role, :analyst) }

    it "returns true if user has the role" do
      user.roles << role
      expect(user.role?("analyst")).to be true
    end

    it "returns false if user does not have the role" do
      expect(user.role?("manager")).to be false
    end
  end

  describe "#active_for_authentication?" do
    it "returns true when user is active" do
      user = create(:user, active: true)
      expect(user.active_for_authentication?).to be true
    end

    it "returns false when user is inactive" do
      user = create(:user, active: false)
      expect(user.active_for_authentication?).to be false
    end
  end

  describe "#inactive_message" do
    it "returns :account_inactive when inactive" do
      user = create(:user, active: false)
      expect(user.inactive_message).to eq(:account_inactive)
    end
  end

  describe "scopes" do
    let!(:active_user) { create(:user, name: "Zeno", active: true) }
    let!(:inactive_user) { create(:user, name: "Alpha", active: false) }

    it ".active" do
      expect(described_class.active).to include(active_user)
      expect(described_class.active).not_to include(inactive_user)
    end

    it ".inactive" do
      expect(described_class.inactive).to include(inactive_user)
      expect(described_class.inactive).not_to include(active_user)
    end

    it ".search" do
      expect(described_class.search("Zeno")).to include(active_user)
      expect(described_class.search("Alpha")).to include(inactive_user)
    end

    it ".ordered_by_active_and_name" do
      # Active first, then name.
      # Alpha is inactive, Zeno is active. So Zeno should be first.
      expect(described_class.ordered_by_active_and_name.to_a).to eq([ active_user, inactive_user ])
    end
  end
end
