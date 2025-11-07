require 'rails_helper'

RSpec.describe Contract, type: :model do
  subject { build(:contract) }

  describe 'associations' do
    it { should belong_to(:supplier) }
    it { should have_many(:payments).dependent(:destroy) }
    it { should have_many(:invoices).through(:payments) }
  end

  describe 'validations' do
    it { should validate_presence_of(:start_date) }
    it { should validate_presence_of(:end_date) }
    it { should validate_presence_of(:contract_type) }
    it { should validate_presence_of(:object_name) }
    it { should validate_presence_of(:total_value) }
    it { should validate_presence_of(:process) }
    it { should validate_numericality_of(:total_value).is_greater_than(0) }
    it { should allow_value(nil).for(:monthly_value) }
    it { should allow_value(100.50).for(:monthly_value) }
    it { should_not allow_value(0).for(:monthly_value) }
    it { should_not allow_value(-10).for(:monthly_value) }

    it 'validates end_date is after start_date' do
      contract = build(:contract, start_date: Date.current, end_date: Date.current - 1.day)
      expect(contract).not_to be_valid
      expect(contract.errors[:end_date]).to include('deve ser posterior à data de início')
    end
  end

  describe '#paid_value' do
    let(:contract) { build(:contract) }
    let(:invoice1) { build(:invoice, paid_value: 500) }
    let(:invoice2) { build(:invoice, paid_value: 300) }
    let(:invoices_relation) { double('invoices_relation') }

    before do
      allow(contract).to receive(:invoices).and_return(invoices_relation)
      allow(invoices_relation).to receive(:sum).with(:paid_value).and_return(800)
    end

    it 'returns sum of all invoices paid_value' do
      expect(contract.paid_value).to eq(800)
    end
  end
end
