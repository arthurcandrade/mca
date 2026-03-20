# frozen_string_literal: true

require "rails_helper"

RSpec.describe Payment, type: :model do
  describe "validations" do
    subject { build(:payment) }

    it { is_expected.to validate_presence_of(:description) }
    it { is_expected.to validate_length_of(:description).is_at_most(100) }
  end

  describe "associations" do
    it { is_expected.to belong_to(:contract) }
    it { is_expected.to have_many(:invoices).dependent(:destroy) }
    it { is_expected.to have_many(:invoice_commitment_notes).through(:invoices) }
    it { is_expected.to have_many(:commitment_notes).through(:invoice_commitment_notes) }
  end
end
