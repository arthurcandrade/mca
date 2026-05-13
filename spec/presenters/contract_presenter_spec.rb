# frozen_string_literal: true

require "rails_helper"

RSpec.describe ContractPresenter, type: :presenter do
  let(:supplier) { create(:supplier) }
  let(:base_contract) do
    create(:contract, :contrato_base,
           supplier: supplier,
           total_value_cents: 100_000_00, # 100k
           monthly_value_cents: 10_000_00)
  end
  let(:additive_contract) do
    create(:contract, :aditivo,
           supplier: supplier,
           base_contract: base_contract,
           additive_term_type: :prorrogacao_vigencia,
           total_value_cents: 50_000_00, # 50k
           monthly_value_cents: 5_000_00)
  end

  let(:presenter) { described_class.new(base_contract) }
  let(:additive_presenter) { described_class.new(additive_contract) }

  before do
    # Force the base contract to self-reference as per the model callback
    base_contract.update_column(:base_contract_id, base_contract.id)
    additive_contract # ensures it is created
  end

  describe "#initial_value" do
    it "returns the base contract total value" do
      expect(presenter.initial_value.cents).to eq(100_000_00)
      expect(additive_presenter.initial_value.cents).to eq(100_000_00)
    end
  end

  describe "#current_value" do
    it "returns the sum of all contracts sharing the same base_contract_id" do
      # 100k (base) + 50k (additive)
      expect(presenter.current_value.cents).to eq(150_000_00)
      expect(additive_presenter.current_value.cents).to eq(150_000_00)
    end
  end

  describe "payment and balance calculations" do
    let(:payment_base) { create(:payment, contract: base_contract) }
    let(:payment_additive) { create(:payment, contract: additive_contract) }

    let(:cn_base) { create(:commitment_note, contract: base_contract, commited_value_cents: 40_000_00) }
    let(:cn_additive) { create(:commitment_note, contract: additive_contract, commited_value_cents: 20_000_00) }

    let(:invoice_base) { create(:invoice, payment: payment_base) }
    let(:invoice_additive) { create(:invoice, payment: payment_additive) }

    before do
      create(:invoice_commitment_note, invoice: invoice_base, commitment_note: cn_base, used_value_cents: 10_000_00)
      create(:invoice_commitment_note, invoice: invoice_additive, commitment_note: cn_additive, used_value_cents: 5_000_00)
    end

    describe "#accumulated_paid_value" do
      it "sums the used_value_cents for all contracts under the same base_contract_id" do
        # 10k (base) + 5k (additive) = 15k
        expect(presenter.accumulated_paid_value.cents).to eq(15_000_00)
        expect(additive_presenter.accumulated_paid_value.cents).to eq(15_000_00)
      end
    end

    describe "#current_paid_value" do
      it "sums the used_value_cents only for the current contract" do
        expect(presenter.current_paid_value.cents).to eq(10_000_00)
        expect(additive_presenter.current_paid_value.cents).to eq(5_000_00)
      end
    end

    describe "#current_balance" do
      it "calculates total_value minus current_paid_value" do
        # Base: 100k - 10k = 90k
        expect(presenter.current_balance.cents).to eq(90_000_00)
        # Additive: 50k - 5k = 45k
        expect(additive_presenter.current_balance.cents).to eq(45_000_00)
      end
    end

    describe "#available_balance" do
      it "calculates current_balance minus remaining commitment notes" do
        # Base current_balance = 90k
        # Base remaining cn = 40k (commited) - 10k (used) = 30k
        # Available = 90k - 30k = 60k
        expect(presenter.available_balance.cents).to eq(60_000_00)

        # Additive current_balance = 45k
        # Additive remaining cn = 20k (commited) - 5k (used) = 15k
        # Available = 45k - 15k = 30k
        expect(additive_presenter.available_balance.cents).to eq(30_000_00)
      end
    end

    describe "#current_execution_percentage" do
      it "calculates the percentage of the current contract paid value against its total value" do
        # Base: 10k / 100k = 10%
        expect(presenter.current_execution_percentage).to eq(10.0)
        # Additive: 5k / 50k = 10%
        expect(additive_presenter.current_execution_percentage).to eq(10.0)
      end

      it "returns 0.0 if total value is 0" do
        base_contract.update_column(:total_value_cents, 0)
        expect(presenter.current_execution_percentage).to eq(0.0)
      end
    end

    describe "#global_execution_percentage" do
      it "calculates the percentage of accumulated paid value against current global value" do
        # Accumulated = 15k, Global = 150k => 10%
        expect(presenter.global_execution_percentage).to eq(10.0)
      end

      it "returns 0.0 if global value is 0" do
        base_contract.update_column(:total_value_cents, 0)
        additive_contract.update_column(:total_value_cents, 0)
        expect(presenter.global_execution_percentage).to eq(0.0)
      end
    end
  end
end
