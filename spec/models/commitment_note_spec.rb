require 'rails_helper'

RSpec.describe CommitmentNote, type: :model do
  describe 'validations' do
    subject { build(:commitment_note) }

    it { is_expected.to validate_presence_of(:process) }
    it { is_expected.to validate_presence_of(:source_number) }
    it { is_expected.to validate_presence_of(:action_identifier) }
    it { is_expected.to validate_presence_of(:document_number) }
    it { is_expected.to validate_uniqueness_of(:document_number) }
    it { is_expected.to validate_presence_of(:commited_value) }
    it { is_expected.to validate_numericality_of(:commited_value).is_greater_than(0) }
    it { is_expected.to validate_presence_of(:expense_nature) }
    it { is_expected.to validate_presence_of(:nature_description) }

    context 'custom validations' do
      it 'validates reserved_value_cannot_be_greater_than_commited_value' do
        commitment_note = build(:commitment_note, commited_value: 100)
        allow(commitment_note).to receive(:reserved_value).and_return(200)

        expect(commitment_note).not_to be_valid
        expect(commitment_note.errors[:reserved_value]).to include("Valor reservado não pode ser maior que o valor empenhado")
      end
    end
  end

  describe 'associations' do
    it { is_expected.to belong_to(:financial_resource_type) }
    it { is_expected.to have_many(:invoice_commitment_notes).dependent(:destroy) }
    it { is_expected.to have_many(:invoices).through(:invoice_commitment_notes) }
    it { is_expected.to have_many(:payments).through(:invoices) }
  end

  describe 'scopes' do
    describe '.search' do
      let!(:note1) { create(:commitment_note, document_number: '123456', source_number: 'SOURCE1') }
      let!(:note2) { create(:commitment_note, document_number: '654321', source_number: 'SOURCE2') }

      it 'returns matching commitment notes by document number' do
        expect(described_class.search('123')).to include(note1)
        expect(described_class.search('123')).not_to include(note2)
      end

      it 'returns matching commitment notes by source number' do
        expect(described_class.search('SOURCE2')).to include(note2)
        expect(described_class.search('SOURCE2')).not_to include(note1)
      end

      it 'returns all commitment notes when query is blank' do
        expect(described_class.search(nil)).to include(note1, note2)
      end
    end
  end

  describe '#to_label' do
    let(:commitment_note) { create(:commitment_note, document_number: 'DOC123', source_number: 'SRC456', commited_value: 1000) }

    it 'returns a formatted string' do
      expect(commitment_note.to_label).to include('DOC123.SRC456')
    end
  end
end
