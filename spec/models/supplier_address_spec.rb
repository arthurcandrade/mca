# frozen_string_literal: true

require "rails_helper"

RSpec.describe SupplierAddress, type: :model do
  describe "associations" do
    it { is_expected.to belong_to(:supplier) }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:postal_code) }

    it "validates format of postal_code" do
      address = build(:supplier_address, postal_code: "1234567") # too short
      expect(address).not_to be_valid

      address = build(:supplier_address, postal_code: "123456789") # too long
      expect(address).not_to be_valid

      address = build(:supplier_address, postal_code: "12345678") # exact
      expect(address).to be_valid
    end

    it { is_expected.to validate_presence_of(:street_address) }
    it { is_expected.to validate_length_of(:street_address).is_at_least(2).is_at_most(100) }

    it { is_expected.to validate_presence_of(:district) }
    it { is_expected.to validate_length_of(:district).is_at_least(2).is_at_most(100) }

    it { is_expected.to validate_presence_of(:city) }
    it { is_expected.to validate_length_of(:city).is_at_least(2).is_at_most(100) }

    it { is_expected.to validate_presence_of(:state) }
    it { is_expected.to validate_length_of(:state).is_at_least(2).is_at_most(100) }

    it { is_expected.to validate_length_of(:complement).is_at_most(100) }
  end

  describe "callbacks" do
    it "removes non-digits from postal_code before saving" do
      address = build(:supplier_address, postal_code: "12.345-678")
      address.valid? # trigger callbacks
      expect(address.postal_code).to eq("12345678")
    end
  end

  describe "#formatted_postal_code" do
    it "formats exactly 8 digits to ddddd-ddd" do
      address = build(:supplier_address, postal_code: "12345678")
      expect(address.formatted_postal_code).to eq("12345-678")
    end

    it "returns nil if blank" do
      address = build(:supplier_address, postal_code: nil)
      expect(address.formatted_postal_code).to be_nil
    end
  end
end
