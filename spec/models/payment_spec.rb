require 'rails_helper'

RSpec.describe Payment, type: :model do
  let(:commitment_note) { double('commitment_note', remaining_value: 1000, marked_for_destruction?: false) }
  subject { build(:payment) }

  before do
    allow(subject).to receive(:commitment_note).and_return(commitment_note)
  end

  describe 'associations' do
    it { should belong_to(:contract) }
    it { should have_many(:invoices).dependent(:destroy) }
    it { should belong_to(:commitment_note).optional }
  end

  describe '#invoices_total_paid_value' do
    let(:payment) { build(:payment) }
    let(:invoices_relation) { double('invoices_relation') }

    before do
      allow(payment).to receive(:invoices).and_return(invoices_relation)
      allow(invoices_relation).to receive(:sum).with(:paid_value).and_return(1500)
    end

    it 'returns sum of all invoices paid_value' do
      expect(payment.invoices_total_paid_value).to eq(1500)
    end
  end

  describe 'validations' do
    describe '#commitment_note_remaining_value_cannot_be_lower_than_zero' do
      let(:commitment_note) { double('commitment_note', marked_for_destruction?: false) }
      let(:payment) { build(:payment) }

      before do
        allow(payment).to receive(:commitment_note).and_return(commitment_note)
        allow(payment).to receive(:invoices_total_paid_value).and_return(1000)
      end

      context 'when commitment_note remaining_value is lower than invoices total' do
        before do
          allow(commitment_note).to receive(:remaining_value).and_return(500)
        end

        it 'adds error to commitment_note' do
          payment.valid?
          expect(payment.errors[:commitment_note]).to include('não possui reserva suficiente para o Total das Faturas.')
        end
      end

      context 'when commitment_note remaining_value is sufficient' do
        before do
          allow(commitment_note).to receive(:remaining_value).and_return(1500)
        end

        it 'does not add error' do
          payment.valid?
          expect(payment.errors[:commitment_note]).to be_empty
        end
      end
    end
  end
end
