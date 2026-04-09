# frozen_string_literal: true

require "rails_helper"

RSpec.describe Contract, type: :model do
  describe "validations" do
    subject(:contract) { build(:contract) }

    it { is_expected.to validate_presence_of(:start_date) }
    it { is_expected.to validate_presence_of(:end_date) }
    it { is_expected.to validate_presence_of(:contract_type) }

    it {
      expect(contract).to define_enum_for(:contract_type).with_values(
        contrato_base: 1, aditivo_1: 2, aditivo_2: 3, aditivo_3: 4, aditivo_4: 5,
        aditivo_5: 6, aditivo_6: 7, aditivo_7: 8, aditivo_8: 9, aditivo_9: 10, aditivo_10: 11
      )
    }

    it {
      expect(contract).to define_enum_for(:additive_term_type).with_values(
        prorrogacao_vigencia: 1, reajuste_contratual: 2
      )
    }

    it { is_expected.to validate_presence_of(:object_name) }
    it { is_expected.to validate_length_of(:object_name).is_at_most(80) }
    it { is_expected.to validate_presence_of(:description) }
    it { is_expected.to validate_presence_of(:notice_number) }

    it { is_expected.to validate_numericality_of(:monthly_value).is_greater_than(0).allow_nil }

    it { is_expected.to validate_presence_of(:process) }
    it { is_expected.to validate_length_of(:process).is_at_most(16) }
  end

  describe "#active?" do
    let(:contract) { build(:contract) }

    it "returns true if current date is within start and end date" do
      contract.start_date = Date.current - 1.month
      contract.end_date = Date.current + 1.month
      expect(contract.active?).to be true
    end

    it "returns false if current date is before start date" do
      contract.start_date = Date.current + 1.month
      contract.end_date = Date.current + 2.months
      expect(contract.active?).to be false
    end

    it "returns false if current date is after end date" do
      contract.start_date = Date.current - 2.months
      contract.end_date = Date.current - 1.month

      # Bypass validation just for testing this specific state
      contract.save!(validate: false)
      expect(contract.active?).to be false
    end
  end

  describe "#full_contract_type_name" do
    let(:contract) { build(:contract) }

    it "returns only the base description when contrato_base" do
      contract.contract_type = "contrato_base"
      contract.additive_term_type = nil
      expect(contract.full_contract_type_name).to eq(I18n.t("enums.contract.contract_type.contrato_base"))
    end

    it "returns the concatenated description when it is an additive term" do
      contract.contract_type = "aditivo_1"
      contract.additive_term_type = "prorrogacao_vigencia"

      expected_base = I18n.t("enums.contract.contract_type.aditivo_1")
      expected_complement = I18n.t("enums.contract.additive_term_type.prorrogacao_vigencia")

      expect(contract.full_contract_type_name).to eq("#{expected_base} - #{expected_complement}")
    end
  end

  describe "#additive_term_type_presence" do
    let(:contract) { build(:contract) }

    it "is valid when contrato_base and no additive_term_type" do
      contract.contract_type = "contrato_base"
      contract.additive_term_type = nil
      expect(contract).to be_valid
    end

    it "is invalid when contrato_base has an additive_term_type" do
      contract.contract_type = "contrato_base"
      contract.additive_term_type = "prorrogacao_vigencia"
      expect(contract).not_to be_valid
      expect(contract.errors[:additive_term_type]).to include("não deve ser preenchido para Contrato Base")
    end

    it "is valid when additive has an additive_term_type" do
      contract.contract_type = "aditivo_1"
      contract.additive_term_type = "reajuste_contratual"
      expect(contract).to be_valid
    end

    it "is invalid when additive lacks an additive_term_type" do
      contract.contract_type = "aditivo_2"
      contract.additive_term_type = nil
      expect(contract).not_to be_valid
      expect(contract.errors[:additive_term_type]).to include("deve ser informado para Termos Aditivos")
    end
  end

  describe "#total_value_greater_than_monthly_value" do
    let(:contract) { build(:contract) }

    it "is valid when monthly is less than total" do
      contract.total_value = 12_000
      contract.monthly_value = 1000
      expect(contract).to be_valid
    end

    it "is invalid when monthly is greater than total" do
      contract.total_value = 5000
      contract.monthly_value = 6000
      expect(contract).not_to be_valid
      expect(contract.errors[:monthly_value]).to include("não pode ser maior que o valor total")
    end
  end

  describe "scopes" do
    let!(:active_contract) { create(:contract, start_date: 1.month.ago, end_date: 1.month.from_now) }
    let!(:finished_contract) { create(:contract, start_date: 2.months.ago, end_date: 1.month.ago) }

    describe ".in_execution" do
      it "returns only contracts in execution" do
        expect(described_class.in_execution).to include(active_contract)
        expect(described_class.in_execution).not_to include(finished_contract)
      end
    end

    describe ".search" do
      it "returns contracts matching the object name" do
        contract = create(:contract, object_name: "Limpeza")
        expect(described_class.search("Limp")).to include(contract)
      end

      it "returns contracts matching the process number" do
        contract = create(:contract, process: "123/2024")
        expect(described_class.search("123")).to include(contract)
      end
    end
  end

  describe "#paid_value" do
    let(:contract) { create(:contract) }
    let(:payment) { create(:payment, contract: contract) }
    let(:invoice) { create(:invoice, payment: payment) }
    let(:commitment_note) { create(:commitment_note, contract: contract) }

    it "returns the sum of used values from all invoices" do
      create(:invoice_commitment_note, invoice: invoice, commitment_note: commitment_note, used_value: 500)
      expect(contract.paid_value).to eq(Money.new(50_000, "BRL"))
    end
  end

  describe "associations" do
    it { is_expected.to belong_to(:supplier) }
    it { is_expected.to belong_to(:contract_plan).optional }
    it { is_expected.to have_many(:payments) }
  end
end
