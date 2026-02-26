require 'rails_helper'

RSpec.describe Contract, type: :model do
  describe 'validations' do
    subject { build(:contract) }

    it { is_expected.to validate_presence_of(:start_date) }
    it { is_expected.to validate_presence_of(:end_date) }
    it { is_expected.to validate_presence_of(:contract_type) }
    it { is_expected.to validate_presence_of(:object_name) }
    it { is_expected.to validate_length_of(:object_name).is_at_least(3).is_at_most(200) }
    it { is_expected.to validate_presence_of(:description) }
    it { is_expected.to validate_presence_of(:total_value) }
    it { is_expected.to validate_numericality_of(:total_value).is_greater_than(0) }
    it { is_expected.to validate_presence_of(:process) }
  end

  describe '#active?' do
    let(:contract) { build(:contract) }

    it 'returns true if current date is within start and end date' do
      contract.start_date = Date.current - 1.month
      contract.end_date = Date.current + 1.month
      expect(contract.active?).to be true
    end

    it 'returns false if current date is before start date' do
      contract.start_date = Date.current + 1.month
      contract.end_date = Date.current + 2.months
      expect(contract.active?).to be false
    end

    it 'returns false if current date is after end date' do
      contract.start_date = Date.current - 2.months
      contract.end_date = Date.current - 1.month

      # Bypass validation just for testing this specific state
      contract.save!(validate: false)
      expect(contract.active?).to be false
    end
  end

  describe 'associations' do
    it { is_expected.to belong_to(:supplier) }
    it { is_expected.to have_many(:payments) }
  end
end
