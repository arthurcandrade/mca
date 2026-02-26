require 'rails_helper'

RSpec.describe PaymentType, type: :model do
  describe 'validations' do
    it { is_expected.to validate_presence_of(:name) }

    it "allows true for active" do
      subject.name = "Test"
      subject.active = true
      expect(subject).to be_valid
    end

    it "allows false for active" do
      subject.name = "Test"
      subject.active = false
      expect(subject).to be_valid
    end

    it "does not allow nil for active" do
      subject.name = "Test"
      subject.active = nil
      subject.valid?
      expect(subject.errors[:active]).to include("A situação não está incluída na lista")
    end
  end

  describe 'associations' do
    it { is_expected.to have_many(:commitment_notes).dependent(:restrict_with_error) }
  end

  describe 'scopes' do
    describe '.active' do
      let!(:active_type) { create(:payment_type, active: true) }
      let!(:inactive_type) { create(:payment_type, active: false) }

      it 'returns only active payment types' do
        expect(described_class.active).to include(active_type)
        expect(described_class.active).not_to include(inactive_type)
      end
    end
  end
end
