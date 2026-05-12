# frozen_string_literal: true

require "rails_helper"

RSpec.describe Payment, type: :model do
  describe "validations" do
    subject(:payment) { build(:payment) }

    it { is_expected.to validate_presence_of(:description) }
    it { is_expected.to validate_length_of(:description).is_at_most(80) }
    it { is_expected.to validate_presence_of(:start_date) }
    it { is_expected.to validate_presence_of(:end_date) }
    it { is_expected.to validate_presence_of(:reference_month) }

    it {
      expect(payment).to define_enum_for(:reference_month).with_values(
        janeiro: 1, fevereiro: 2, marco: 3, abril: 4, maio: 5, junho: 6,
        julho: 7, agosto: 8, setembro: 9, outubro: 10, novembro: 11, dezembro: 12
      )
    }

    it "validates that end_date is after start_date" do
      payment.start_date = Date.current
      payment.end_date = Date.current - 1.day
      expect(payment).not_to be_valid
      expect(payment.errors[:end_date]).to include("deve ser posterior à data de início")
    end

    it { is_expected.to validate_length_of(:process).is_at_most(16) }
    it { is_expected.to allow_value("123456").for(:process) }
    it { is_expected.not_to allow_value("123-456").for(:process) }
    it { is_expected.not_to allow_value("abc").for(:process) }
  end

  describe "associations" do
    it { is_expected.to belong_to(:contract) }
    it { is_expected.to have_many(:invoices).dependent(:destroy) }
    it { is_expected.to have_many(:invoice_commitment_notes).through(:invoices) }
    it { is_expected.to have_many(:commitment_notes).through(:invoice_commitment_notes) }
  end
end
