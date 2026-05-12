# frozen_string_literal: true

require "rails_helper"

RSpec.describe Invoice, type: :model do
  describe "validations" do
    subject(:invoice) { build(:invoice) }

    it { is_expected.to validate_presence_of(:identification) }
    it { is_expected.to validate_uniqueness_of(:identification) }
    it { is_expected.to validate_length_of(:identification).is_at_most(64) }
    it { is_expected.to validate_presence_of(:due_date) }
    it { is_expected.to validate_presence_of(:status) }
    it { is_expected.to define_enum_for(:status).with_values(pending: 1, paid: 2) }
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

  describe "#computed_status" do
    let(:payment) { build(:payment, notice_date: notice_date) }
    let(:invoice) { build(:invoice, payment: payment, status: status, due_date: due_date) }
    let(:notice_date) { Date.current }
    let(:due_date) { notice_date + 1.day }
    let(:status) { :pending }

    context "when status is pending" do
      context "when due_date is after payment notice_date" do
        let(:due_date) { notice_date + 1.day }

        it "returns :overdue" do
          expect(invoice.computed_status).to eq(:overdue)
        end
      end

      context "when due_date is on or before payment notice_date" do
        let(:due_date) { notice_date }

        it "returns :pending" do
          expect(invoice.computed_status).to eq(:pending)
        end
      end

      context "when payment notice_date is nil" do
        let(:notice_date) { nil }
        let(:due_date) { Date.current - 1.day }

        it "returns :pending" do
          expect(invoice.computed_status).to eq(:pending)
        end
      end

      context "when due_date is nil" do
        let(:due_date) { nil }

        it "returns :pending" do
          expect(invoice.computed_status).to eq(:pending)
        end
      end
    end

    context "when status is paid" do
      let(:status) { :paid }
      let(:due_date) { notice_date - 1.day }

      it "returns :paid even if overdue" do
        expect(invoice.computed_status).to eq(:paid)
      end
    end
  end
end
