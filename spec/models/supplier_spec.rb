# frozen_string_literal: true

require "rails_helper"

RSpec.describe Supplier, type: :model do
  describe "validations" do
    subject { build(:supplier) }

    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:document_identifier) }
  end

  describe "scopes" do
    let!(:supplier_with_active_contract) { create(:supplier, name: "Alpha") }
    let!(:supplier_with_no_active_contract) { create(:supplier, name: "Beta") }
    let!(:active_contract) do
      create(:contract, supplier: supplier_with_active_contract, start_date: 1.month.ago, end_date: 1.month.from_now)
    end
    let!(:finished_contract) do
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

  describe "associations" do
    it { is_expected.to have_many(:contracts) }
    it { is_expected.to have_many(:supplier_contacts) }
  end
end
