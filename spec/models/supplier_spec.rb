# frozen_string_literal: true

require "rails_helper"

RSpec.describe Supplier, type: :model do
  describe "validations" do
    subject { build(:supplier) }

    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_length_of(:name).is_at_most(100) }
    it { is_expected.to validate_length_of(:trade).is_at_most(100) }
    it { is_expected.to validate_presence_of(:document_identifier) }

    context "when validating uniqueness" do
      before { create(:supplier, document_identifier: "12345678901234") }

      it { is_expected.to validate_uniqueness_of(:document_identifier).case_insensitive }
    end

    it "validates format of document_identifier (CNPJ)" do
      expect(build(:supplier, document_identifier: "1234567890123")).not_to be_valid
      expect(build(:supplier, document_identifier: "12345678901234")).to be_valid
    end
  end

  describe "scopes" do
    let!(:supplier_with_active_contract) { create(:supplier, name: "Alpha") }
    let!(:supplier_with_no_active_contract) { create(:supplier, name: "Beta") }

    before do
      create(:contract, supplier: supplier_with_active_contract, start_date: 1.month.ago, end_date: 1.month.from_now)
      create(:contract, supplier: supplier_with_no_active_contract, start_date: 2.months.ago, end_date: 1.month.ago)
    end

    describe ".active" do
      it "includes suppliers with at least one contract in execution" do
        expect(described_class.active).to include(supplier_with_active_contract)
      end

      it "excludes suppliers with no contracts in execution" do
        expect(described_class.active).not_to include(supplier_with_no_active_contract)
      end
    end

    describe ".inactive" do
      it "includes suppliers with no contracts in execution" do
        expect(described_class.inactive).to include(supplier_with_no_active_contract)
      end

      it "excludes suppliers with at least one contract in execution" do
        expect(described_class.inactive).not_to include(supplier_with_active_contract)
      end
    end

    describe ".search" do
      it "filters by name" do
        expect(described_class.search("Alpha")).to include(supplier_with_active_contract)
        expect(described_class.search("Alpha")).not_to include(supplier_with_no_active_contract)
      end
    end
  end

  describe "#clean_document_identifier" do
    it "removes non-digit characters before validation" do
      supplier = build(:supplier, document_identifier: "12.345.678/0001-90")
      supplier.validate
      expect(supplier.document_identifier).to eq("12345678000190")
    end
  end

  describe "#formatted_document_identifier" do
    it "returns the CNPJ formatted with mask" do
      supplier = build(:supplier, document_identifier: "12345678000190")
      expect(supplier.formatted_document_identifier).to eq("12.345.678/0001-90")
    end
  end

  describe "associations" do
    it { is_expected.to have_many(:contracts) }
    it { is_expected.to have_many(:supplier_contacts) }
    it { is_expected.to have_one(:supplier_address) }
  end
end
