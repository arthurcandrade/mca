require 'rails_helper'

RSpec.describe User, type: :model do
  describe 'associations' do
    it { should have_many(:assignments).dependent(:destroy) }
    it { should have_many(:roles).through(:assignments) }
  end

  describe 'validations' do
    it { should validate_presence_of(:name) }
    it { should validate_presence_of(:registration) }
    it { should validate_presence_of(:email) }

    subject { build(:user, email: "unique@tjgo.jus.br") }
    it { should validate_uniqueness_of(:registration) }
    it { should validate_uniqueness_of(:email).case_insensitive }

    it 'is valid with a @tjgo.jus.br email' do
      user = build(:user, email: 'valid.user@tjgo.jus.br')
      expect(user).to be_valid
    end

    it 'is invalid with a non-tjgo email' do
      user = build(:user, email: 'invalid@gmail.com')
      expect(user).not_to be_valid
      expect(user.errors[:email]).to include("deve terminar com @tjgo.jus.br")
    end
  end

  describe '#has_role?' do
    let(:user) { create(:user) }
    let(:role) { create(:role, slug: 'analyst') }

    it 'returns true if user has the role' do
      user.roles << role
      expect(user.has_role?('analyst')).to be true
    end

    it 'returns false if user does not have the role' do
      expect(user.has_role?('manager')).to be false
    end
  end

  describe '#active_for_authentication?' do
    it 'returns true when user is active' do
      user = create(:user, active: true)
      expect(user.active_for_authentication?).to be true
    end

    it 'returns false when user is inactive' do
      user = create(:user, active: false)
      expect(user.active_for_authentication?).to be false
    end
  end

  describe '#inactive_message' do
    it 'returns :account_inactive when inactive' do
      user = create(:user, active: false)
      expect(user.inactive_message).to eq(:account_inactive)
    end
  end
end
