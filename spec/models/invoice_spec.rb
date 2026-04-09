# frozen_string_literal: true

require "rails_helper"

RSpec.describe Invoice, type: :model do
  describe "validations" do
    subject(:invoice) { build(:invoice) }

    it { is_expected.to validate_presence_of(:identification) }
    it { is_expected.to validate_uniqueness_of(:identification) }
    it { is_expected.to validate_length_of(:identification).is_at_most(64) }
    it { is_expected.to validate_presence_of(:start_date) }
    it { is_expected.to validate_presence_of(:end_date) }
    it { is_expected.to validate_presence_of(:reference_month) }

    it {
      expect(invoice).to define_enum_for(:reference_month).with_values(
        janeiro: 1, fevereiro: 2, marco: 3, abril: 4, maio: 5, junho: 6,
        julho: 7, agosto: 8, setembro: 9, outubro: 10, novembro: 11, dezembro: 12
      )
    }

    it "validates that end_date is after start_date" do
      invoice.start_date = Date.current
      invoice.end_date = Date.current - 1.day
      expect(invoice).not_to be_valid
      expect(invoice.errors[:end_date]).to include("deve ser posterior à data de início")
    end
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

  describe "associations" do
    it { is_expected.to belong_to(:payment) }
    it { is_expected.to have_many(:invoice_commitment_notes).dependent(:destroy) }
    it { is_expected.to have_many(:commitment_notes).through(:invoice_commitment_notes) }
    it { is_expected.to have_one(:contract).through(:payment) }
    it { is_expected.to accept_nested_attributes_for(:invoice_commitment_notes).allow_destroy(true) }
  end
end
