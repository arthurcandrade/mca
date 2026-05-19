# frozen_string_literal: true

require "rails_helper"

RSpec.describe DashboardPresenter, type: :presenter do
  let(:user) { create(:user) }
  let(:presenter) { described_class.new(user) }

  describe "#pca_completion_percentage" do
    let(:current_year) { Date.current.year.to_s }

    context "when there are no contract plans" do
      it "returns 0.0" do
        expect(presenter.pca_completion_percentage).to eq(0.0)
      end
    end

    context "when there are contract plans with mixed statuses" do
      before do
        create(:contract_plan, status: :andamento, pca_year: current_year)
        create(:contract_plan, status: :sobrestado, pca_year: current_year)
        create(:contract_plan, status: :gestao, pca_year: current_year)
        create(:contract_plan, status: :arquivo, pca_year: current_year)
        create(:contract_plan, status: :gestao, pca_year: (Date.current.year - 1).to_s) # different year
      end

      it "calculates percentage of gestao + arquivo as completed only for the current year" do
        expect(presenter.pca_completion_percentage).to eq(50.0)
      end
    end

    context "when all plans are completed" do
      before do
        create(:contract_plan, status: :gestao, pca_year: current_year)
        create(:contract_plan, status: :arquivo, pca_year: current_year)
      end

      it "returns 100.0" do
        expect(presenter.pca_completion_percentage).to eq(100.0)
      end
    end
  end

  describe "#active_contracts_count" do
    before do
      create(:contract, start_date: 1.month.ago, end_date: 1.month.from_now)
      create(:contract, start_date: 2.months.ago, end_date: 1.month.ago)
    end

    it "counts only contracts currently in execution" do
      expect(presenter.active_contracts_count).to eq(1)
    end
  end

  describe "financial metrics" do
    let(:contract) { create(:contract, start_date: 1.month.ago, end_date: 1.month.from_now) }
    let(:commitment_note) { create(:commitment_note, contract: contract, commited_value_cents: 50_000_00) }
    let(:payment) { create(:payment, contract: contract) }
    let(:invoice) { create(:invoice, payment: payment) }

    before do
      create(:invoice_commitment_note, invoice: invoice, commitment_note: commitment_note, used_value_cents: 10_000_00)
    end

    describe "#total_committed" do
      it "sums commited_value_cents of commitment notes for in-execution contracts" do
        expect(presenter.total_committed).to eq(Money.new(50_000_00, "BRL"))
      end
    end

    describe "#total_paid" do
      it "sums used_value_cents of invoice commitment notes for in-execution contracts" do
        expect(presenter.total_paid).to eq(Money.new(10_000_00, "BRL"))
      end
    end

    describe "#total_available" do
      it "calculates total_committed minus total_paid" do
        expect(presenter.total_available).to eq(Money.new(40_000_00, "BRL"))
      end
    end
  end
end
