# frozen_string_literal: true

require "rails_helper"

RSpec.describe Invoice, type: :model do
  describe "validations" do
    subject { build(:invoice) }

    it {
      expect(subject).to define_enum_for(:reference_month).with_values(
        janeiro: 1, fevereiro: 2, marco: 3, abril: 4, maio: 5, junho: 6,
        julho: 7, agosto: 8, setembro: 9, outubro: 10, novembro: 11, dezembro: 12
      )
    }
  end

  describe "#paid_value" do
    let(:invoice) { create(:invoice) }
    let(:commitment_note1) { create(:commitment_note) }
    let(:commitment_note2) { create(:commitment_note) }

    it "returns the sum of used_values of its commitment notes" do
      create(:invoice_commitment_note, invoice: invoice, commitment_note: commitment_note1, used_value: 100)
      create(:invoice_commitment_note, invoice: invoice, commitment_note: commitment_note2, used_value: 250)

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
