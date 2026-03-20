# frozen_string_literal: true

require "rails_helper"

RSpec.describe InvoiceCommitmentNote, type: :model do
  describe "validations" do
    subject { build(:invoice_commitment_note) }

    it { is_expected.to validate_numericality_of(:used_value).is_greater_than(0) }

    describe "uniqueness" do
      subject { create(:invoice_commitment_note) }

      it {
        expect(subject).to validate_uniqueness_of(:commitment_note_id).scoped_to(:invoice_id).with_message("já está vinculada a esta fatura")
      }
    end
  end

  describe "associations" do
    it { is_expected.to belong_to(:invoice) }
    it { is_expected.to belong_to(:commitment_note) }
  end

  describe "custom validations" do
    let(:contract) { create(:contract) }
    let(:other_contract) { create(:contract) }
    let(:payment) { create(:payment, contract: contract) }
    let(:other_payment) { create(:payment, contract: other_contract) }
    let(:invoice) { create(:invoice, payment: payment) }
    let(:commitment_note) { create(:commitment_note, commited_value: 1000) }

    context "commitment_note_must_belong_to_same_contract" do
      it "adds error if commitment_note belongs to a different contract" do
        # Create an invoice belonging to a different contract payment, attached to this note
        other_invoice = create(:invoice, payment: other_payment)
        create(:invoice_commitment_note, invoice: other_invoice, commitment_note: commitment_note, used_value: 100)

        # Now try to attach it to our invoice which belongs to our contract
        icn = build(:invoice_commitment_note, invoice: invoice, commitment_note: commitment_note, used_value: 100)

        expect(icn).not_to be_valid
        expect(icn.errors[:commitment_note_id]).to include("não pode pertencer a um contrato diferente do pagamento da fatura")
      end

      it "is valid if commitment_note belongs to the same contract" do
        same_contract_invoice = create(:invoice, payment: payment)
        create(:invoice_commitment_note, invoice: same_contract_invoice, commitment_note: commitment_note,
                                         used_value: 100)

        icn = build(:invoice_commitment_note, invoice: invoice, commitment_note: commitment_note, used_value: 100)

        expect(icn).to be_valid
      end
    end

    context "used_value_cannot_be_greater_than_remaining_value" do
      it "allows creation when used_value is less than or equal to remaining_value" do
        icn = build(:invoice_commitment_note, invoice: invoice, commitment_note: commitment_note, used_value: 1000)
        expect(icn).to be_valid
      end

      it "adds error when used_value is greater than remaining_value on creation" do
        icn = build(:invoice_commitment_note, invoice: invoice, commitment_note: commitment_note, used_value: 1001)
        expect(icn).not_to be_valid
        expect(icn.errors[:used_value]).to include("não pode ser maior que o valor restante da nota de empenho")
      end

      it "allows update when the difference keeps the new total within the remaining limit" do
        icn = create(:invoice_commitment_note, invoice: invoice, commitment_note: commitment_note, used_value: 500)
        icn.used_value = 800 # 300 increase, perfectly within the remaining 500
        expect(icn).to be_valid
      end

      it "adds error when the new updated used_value exceeds the old used limit + remaining" do
        icn = create(:invoice_commitment_note, invoice: invoice, commitment_note: commitment_note, used_value: 500)
        icn.used_value = 1001 # Remaining when edit opens is 500, but 1001 > (500 + 500)
        expect(icn).not_to be_valid
        expect(icn.errors[:used_value]).to include("não pode ser maior que o valor restante da nota de empenho")
      end
    end
  end
end
