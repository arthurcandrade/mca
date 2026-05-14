# frozen_string_literal: true

require "rails_helper"

RSpec.describe Invoice, type: :model do
  describe "validations" do
    subject(:invoice) { build(:invoice) }

    it { is_expected.to validate_presence_of(:identification) }
    it { is_expected.to validate_uniqueness_of(:identification) }
    it { is_expected.to validate_length_of(:identification).is_at_most(50) }
    it { is_expected.to validate_presence_of(:due_date) }
  end

  describe "associations" do
    it { is_expected.to belong_to(:payment) }
    it { is_expected.to have_many(:invoice_commitment_notes).dependent(:destroy) }
    it { is_expected.to have_many(:commitment_notes).through(:invoice_commitment_notes) }
    it { is_expected.to have_one(:contract).through(:payment) }
    it { is_expected.to accept_nested_attributes_for(:invoice_commitment_notes).allow_destroy(true) }
  end

  describe "#paid_value" do
    let(:invoice) { create(:invoice) }
    let(:first_note) { create(:commitment_note, contract: invoice.payment.contract) }
    let(:second_note) { create(:commitment_note, contract: invoice.payment.contract) }

    it "returns the sum of used_values of its commitment notes" do
      create(:invoice_commitment_note, invoice: invoice, commitment_note: first_note, used_value: 100)
      create(:invoice_commitment_note, invoice: invoice, commitment_note: second_note, used_value: 250)

      expect(invoice.reload.paid_value).to eq(Money.from_amount(350))
    end
  end
end
