# frozen_string_literal: true

require "rails_helper"

RSpec.describe Contract, type: :model do
  subject(:contract) { build(:contract) }

  describe "associations" do
    it { is_expected.to belong_to(:supplier) }
    it { is_expected.to belong_to(:contract_plan).optional(true) }
    it { is_expected.to belong_to(:base_contract).class_name("Contract").optional(true) }
    it { is_expected.to have_many(:additive_contracts).class_name("Contract").with_foreign_key("base_contract_id").dependent(:nullify).inverse_of(:base_contract) }
    it { is_expected.to have_many(:management_team_members).dependent(:destroy).inverse_of(:contract) }
    it { is_expected.to have_many(:payments).dependent(:destroy) }
    it { is_expected.to have_many(:invoices).through(:payments) }
    it { is_expected.to accept_nested_attributes_for(:management_team_members).allow_destroy(true) }
  end

  describe "enums" do
    it "defines contract_type enum" do
      expect(contract).to define_enum_for(:contract_type).with_values(
        contrato_base: 1, aditivo: 2
      )
    end

    it "defines additive_term_type enum" do
      expect(contract).to define_enum_for(:additive_term_type).with_values(
        prorrogacao_vigencia: 1, reajuste_contratual: 2
      )
    end
  end

  describe "monetization" do
    it "monetizes total_value_cents" do
      expect(contract.total_value).to be_a(Money)
    end

    it "monetizes monthly_value_cents" do
      expect(contract.monthly_value).to be_a(Money)
    end
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:start_date) }
    it { is_expected.to validate_presence_of(:end_date) }
    it { is_expected.to validate_presence_of(:contract_type) }
    it { is_expected.to validate_presence_of(:object_name) }
    it { is_expected.to validate_length_of(:object_name).is_at_most(80) }
    it { is_expected.to validate_presence_of(:description) }
    it { is_expected.to validate_length_of(:description).is_at_most(1024) }
    it { is_expected.to validate_presence_of(:process) }
    it { is_expected.to validate_length_of(:process).is_at_most(16) }
    it { is_expected.to validate_presence_of(:notice_number) }
    it { is_expected.to validate_length_of(:notice_number).is_at_most(16) }
    it { is_expected.to validate_numericality_of(:total_value).is_greater_than(0).with_message("O valor total deve ser maior que zero") }
    it { is_expected.to validate_numericality_of(:monthly_value).is_greater_than(0).allow_nil }

    it { is_expected.to allow_value("123456").for(:process) }
    it { is_expected.not_to allow_value("123-456").for(:process) }
    it { is_expected.not_to allow_value("abc").for(:process) }

    describe "uniqueness of contract_plan_id" do
      it "does not allow two contracts to have the same contract_plan_id" do
        contract_plan = create(:contract_plan)
        create(:contract, contract_plan: contract_plan)
        new_contract = build(:contract, contract_plan: contract_plan)

        expect(new_contract).not_to be_valid
        expect(new_contract.errors[:contract_plan_id]).to include("já está em uso")
      end

      it "allows multiple contracts to have nil contract_plan_id" do
        create(:contract, contract_plan: nil)
        new_contract = build(:contract, contract_plan: nil)

        expect(new_contract).to be_valid
      end
    end

    describe "#end_date_after_start_date" do
      it "is invalid if end_date is before start_date" do
        contract.start_date = Date.current
        contract.end_date = Date.current - 1.day
        expect(contract).not_to be_valid
        expect(contract.errors[:end_date]).to include("deve ser posterior à data de início")
      end
    end

    describe "#limit_date_after_start_date" do
      it "is invalid if limit_date is before start_date" do
        contract.start_date = Date.current
        contract.contract_type = "contrato_base"
        contract.validate
        contract.limit_date = Date.current - 1.day

        contract.errors.clear
        contract.send(:limit_date_after_start_date)
        expect(contract.errors[:limit_date]).to include("Data limite deve ser posterior à data de início do aditivo")
      end
    end

    describe "#additive_term_type_presence" do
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
        contract.contract_type = "aditivo"
        contract.additive_term_type = "reajuste_contratual"
        contract.base_contract = create(:contract, contract_type: "contrato_base")
        expect(contract).to be_valid
      end

      it "is invalid when additive lacks an additive_term_type" do
        contract.contract_type = "aditivo"
        contract.additive_term_type = nil
        expect(contract).not_to be_valid
        expect(contract.errors[:additive_term_type]).to include("deve ser informado para Termos Aditivos")
      end
    end

    describe "#total_value_greater_than_monthly_value" do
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

    describe "#prevent_type_change_with_additives" do
      let(:contract_to_change) { create(:contract, contract_type: "contrato_base") }

      it "is valid if it is a base contract and becomes an additive without other additives" do
        contract_to_change.contract_type = "aditivo"
        contract_to_change.additive_term_type = "prorrogacao_vigencia"
        contract_to_change.base_contract = create(:contract, contract_type: "contrato_base")
        expect(contract_to_change).to be_valid
      end

      it "is invalid if it is a base contract, becomes an additive, and has other additives linked to it" do
        create(:contract, contract_type: "aditivo", additive_term_type: "prorrogacao_vigencia", base_contract: contract_to_change)
        contract_to_change.contract_type = "aditivo"
        contract_to_change.additive_term_type = "prorrogacao_vigencia"
        contract_to_change.base_contract = create(:contract, contract_type: "contrato_base")
        expect(contract_to_change).not_to be_valid
        expect(contract_to_change.errors[:contract_type]).to include("não pode ser alterado pois possui Termo Aditivo vinculado")
      end
    end

    describe "base_contract_id presence" do
      it "is valid without base_contract_id for base contract" do
        contract.contract_type = "contrato_base"
        contract.base_contract_id = nil
        expect(contract).to be_valid
      end

      it "is invalid without base_contract_id for additive contract" do
        contract.contract_type = "aditivo"
        contract.additive_term_type = "prorrogacao_vigencia"
        contract.base_contract_id = nil
        expect(contract).not_to be_valid
        expect(contract.errors[:base_contract_id]).to include("não pode ficar em branco")
      end
    end
  end

  describe "callbacks" do
    describe "before_validation :set_limit_date" do
      let(:contract_callback) { build(:contract, start_date: Date.current) }

      it "sets limit_date to 120 months after start_date for base contract" do
        contract_callback.contract_type = "contrato_base"
        contract_callback.validate
        expect(contract_callback.limit_date).to eq(contract_callback.start_date + 120.months)
      end

      it "sets limit_date from base_contract for additive contract" do
        base = create(:contract, contract_type: "contrato_base", start_date: 1.year.ago)
        contract_callback.contract_type = "aditivo"
        contract_callback.additive_term_type = "prorrogacao_vigencia"
        contract_callback.base_contract = base
        contract_callback.validate
        expect(contract_callback.limit_date).to eq(base.limit_date)
      end
    end

    describe "after_save :set_self_as_base_contract" do
      it "sets base_contract_id to itself for base contract" do
        new_contract = create(:contract, contract_type: "contrato_base", base_contract_id: nil)
        expect(new_contract.base_contract_id).to eq(new_contract.id)
      end
    end
  end

  describe "scopes" do
    let!(:active_contract) { create(:contract, start_date: 1.month.ago, end_date: 4.months.from_now) }
    let!(:finished_contract) { create(:contract, start_date: 2.months.ago, end_date: 1.month.ago) }
    let!(:expiring_contract) { create(:contract, start_date: 1.year.ago, end_date: 30.days.from_now) }

    describe ".in_execution" do
      it "returns only contracts in execution" do
        expect(described_class.in_execution).to include(active_contract, expiring_contract)
        expect(described_class.in_execution).not_to include(finished_contract)
      end
    end

    describe ".expiring" do
      it "returns only expiring contracts" do
        expect(described_class.expiring).to include(expiring_contract)
        expect(described_class.expiring).not_to include(active_contract, finished_contract)
      end
    end

    describe ".finished" do
      it "returns only finished contracts" do
        expect(described_class.finished).to include(finished_contract)
        expect(described_class.finished).not_to include(active_contract, expiring_contract)
      end
    end

    describe ".ordered_by_active_and_process" do
      it "orders by active status and then by process descending" do
        c1 = create(:contract, start_date: 1.month.ago, end_date: 1.month.from_now, process: "10")
        c2 = create(:contract, start_date: 1.month.ago, end_date: 1.month.from_now, process: "20")
        c3 = create(:contract, start_date: 1.year.ago, end_date: 6.months.ago, process: "30")

        results = described_class.ordered_by_active_and_process.to_a
        expect(results.index(c2)).to be < results.index(c1)
        expect(results.index(c1)).to be < results.index(c3)
      end
    end

    describe ".search" do
      it "returns contracts matching the object name" do
        c = create(:contract, object_name: "Limpeza")
        expect(described_class.search("Limp")).to include(c)
      end

      it "returns contracts matching the process number" do
        c = create(:contract, process: "1232024")
        expect(described_class.search("123")).to include(c)
      end
    end
  end

  describe "instance methods" do
    describe "#active?" do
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
        expect(contract.active?).to be false
      end
    end

    describe "#expiring?" do
      it "returns true if end date is within the next 60 days" do
        contract.end_date = Date.current + 30.days
        expect(contract.expiring?).to be true
      end

      it "returns true on the end date" do
        contract.end_date = Date.current
        expect(contract.expiring?).to be true
      end

      it "returns false if end date is more than 60 days away" do
        contract.end_date = Date.current + 61.days
        expect(contract.expiring?).to be false
      end

      it "returns false if end date has passed" do
        contract.end_date = Date.current - 1.day
        expect(contract.expiring?).to be false
      end
    end

    describe "#finished?" do
      it "returns true if end date is in the past" do
        contract.end_date = Date.current - 1.day
        expect(contract.finished?).to be true
      end

      it "returns false if end date is today" do
        contract.end_date = Date.current
        expect(contract.finished?).to be false
      end

      it "returns false if end date is in the future" do
        contract.end_date = Date.current + 1.day
        expect(contract.finished?).to be false
      end
    end

    describe "#status" do
      it "returns :expiring when expiring" do
        contract.end_date = Date.current + 30.days
        expect(contract.status).to eq(:expiring)
      end

      it "returns :active when active but not expiring" do
        contract.start_date = Date.current - 1.month
        contract.end_date = Date.current + 4.months
        expect(contract.status).to eq(:active)
      end

      it "returns :finished when neither active nor expiring" do
        contract.start_date = Date.current - 2.months
        contract.end_date = Date.current - 1.month
        expect(contract.status).to eq(:finished)
      end
    end

    describe "#full_contract_type_name" do
      it "returns only the base description when contrato_base" do
        contract.contract_type = "contrato_base"
        contract.additive_term_type = nil
        expect(contract.full_contract_type_name).to eq(I18n.t("enums.contract.contract_type.contrato_base"))
      end

      it "returns the concatenated description when it is an additive term" do
        contract.contract_type = "aditivo"
        contract.additive_term_type = "prorrogacao_vigencia"

        expected_base = I18n.t("enums.contract.contract_type.aditivo")
        expected_complement = I18n.t("enums.contract.additive_term_type.prorrogacao_vigencia")

        expect(contract.full_contract_type_name).to eq("#{expected_base} - #{expected_complement}")
      end
    end

    describe "#paid_value" do
      let(:contract_paid) { create(:contract) }
      let(:payment) { create(:payment, contract: contract_paid) }
      let(:invoice) { create(:invoice, payment: payment) }
      let(:commitment_note) { create(:commitment_note, contract: contract_paid) }

      it "returns the sum of used values from all invoices" do
        create(:invoice_commitment_note, invoice: invoice, commitment_note: commitment_note, used_value: 500)
        expect(contract_paid.paid_value).to eq(Money.new(50_000, "BRL"))
      end
    end
  end
end
