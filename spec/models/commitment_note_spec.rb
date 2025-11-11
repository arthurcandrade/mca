require 'rails_helper'

RSpec.describe CommitmentNote, type: :model do
  subject { build(:commitment_note) }

  describe 'associations' do
    it { should have_many(:payments).dependent(:nullify) }
    it { should have_many(:invoices).through(:payments) }
  end

  describe 'validations' do
    it { should validate_presence_of(:source_number) }
    it { should validate_presence_of(:action_identifier) }
    it { should validate_presence_of(:document_number) }
    it { should validate_uniqueness_of(:document_number) }
    it { should validate_presence_of(:commited_value) }
    it { should validate_numericality_of(:commited_value).is_greater_than(0) }
    it { should validate_presence_of(:expense_nature) }
  end

  describe 'custom validations' do
    let(:supplier) { create(:supplier, document_identifier: '11222333000181') }
    let(:commitment_note) { create(:commitment_note, commited_value: 1000) }
    let(:contract) { create(:contract, supplier: supplier, total_value: 1200) }
    let(:payment) { create(:payment, contract: contract, commitment_note: commitment_note) }
    let!(:invoice) { create(:invoice, paid_value: 800, payment: payment) }

    it 'validates reserved_value cannot be greater than commited_value' do
      commitment_note.commited_value = 500
      commitment_note.valid?
      expect(commitment_note.errors[:reserved_value]).to include('Valor reservado não pode ser maior que o valor empenhado')
    end
  end

  describe '#reserved_value' do
    let(:commitment_note) { create(:commitment_note) }
    let(:invoices_relation) { double('invoices_relation') }

    before do
      allow(commitment_note).to receive(:invoices).and_return(invoices_relation)
      allow(invoices_relation).to receive(:sum).with(:paid_value).and_return(800)
    end

    it 'returns sum of all contracts total_value' do
      expect(commitment_note.reserved_value).to eq(800)
    end
  end

  describe '#remaining_value' do
    let(:commitment_note) { create(:commitment_note, commited_value: 1000) }

    before do
      allow(commitment_note).to receive(:reserved_value).and_return(600)
    end

    it 'returns difference between commited_value and reserved_value' do
      expect(commitment_note.remaining_value).to eq(400)
    end
  end
end
