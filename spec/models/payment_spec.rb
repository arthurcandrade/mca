require 'rails_helper'

RSpec.describe Payment, type: :model do
  describe 'validations' do
    subject { build(:payment) }

    context 'custom validations' do
      let(:contract) { create(:contract) }
      let(:other_contract) { create(:contract) }
      let(:commitment_note) { create(:commitment_note) }

      it 'validates commitment_note remaining value' do
        commitment_note.update(commited_value: 100)
        payment = build(:payment, contract: contract, commitment_note: commitment_note)
        allow(payment).to receive(:invoices_total_paid_value).and_return(200)

        expect(payment).not_to be_valid
        expect(payment.errors[:commitment_note]).to include("não possui reserva suficiente para o Total das Faturas.")
      end

      it 'validates contract consistency' do
        # Create a payment with a different contract for the same commitment note
        create(:payment, contract: other_contract, commitment_note: commitment_note)

        new_payment = build(:payment, contract: contract, commitment_note: commitment_note)

        expect(new_payment).not_to be_valid
        expect(new_payment.errors[:commitment_note]).to include("possui Pagamentos em outro Contrato.")
      end
    end
  end

  describe 'associations' do
    it { is_expected.to belong_to(:contract) }
    it { is_expected.to belong_to(:commitment_note) }
    it { is_expected.to have_many(:invoices).dependent(:destroy) }
  end
end
