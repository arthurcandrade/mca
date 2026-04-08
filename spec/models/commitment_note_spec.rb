# frozen_string_literal: true

require "rails_helper"

RSpec.describe CommitmentNote, type: :model do
  describe "validations" do
    subject(:commitment_note) { build(:commitment_note) }

    it { is_expected.to validate_presence_of(:process) }
    it { is_expected.to validate_presence_of(:source_number) }
    it { is_expected.to validate_presence_of(:action_identifier) }
    it { is_expected.to validate_presence_of(:document_number) }
    it { is_expected.to validate_uniqueness_of(:document_number) }
    it { is_expected.to validate_numericality_of(:commited_value).is_greater_than(0) }
    it { is_expected.to validate_presence_of(:expense_nature) }
    it { is_expected.to validate_length_of(:expense_nature).is_at_most(64) }
    it { is_expected.to validate_presence_of(:nature_description) }
    it { is_expected.to validate_length_of(:nature_description).is_at_most(256) }
    it { is_expected.to validate_length_of(:process).is_at_most(16) }
    it { is_expected.to validate_length_of(:source_number).is_at_most(64) }
    it { is_expected.to validate_length_of(:action_identifier).is_at_most(64) }
    it { is_expected.to validate_length_of(:document_number).is_at_most(64) }

    context "with custom validations" do
      it "validates that reserved_value cannot be greater than commited_value" do
        note = build(:commitment_note, commited_value: 100)
        allow(note).to receive(:reserved_value).and_return(Money.from_amount(200))

        expect(note).not_to be_valid
        expect(note.errors[:reserved_value]).to include("Valor reservado não pode ser maior que o total empenhado")
      end
    end
  end

  describe "associations" do
    it { is_expected.to belong_to(:financial_resource_type) }
    it { is_expected.to have_many(:invoice_commitment_notes).dependent(:destroy) }
    it { is_expected.to have_many(:invoices).through(:invoice_commitment_notes) }
    it { is_expected.to have_many(:payments).through(:invoices) }
  end

  describe "scopes" do
    let(:supplier) { create(:supplier) }
    let!(:note_active) { create(:commitment_note) }
    let!(:note_finished) { create(:commitment_note) }

    before do
      active_contract = create(:contract, supplier: supplier, start_date: 1.month.ago, end_date: 1.month.from_now)
      finished_contract = create(:contract, supplier: supplier, start_date: 2.months.ago, end_date: 1.month.ago)

      invoice_active = create(:invoice, payment: create(:payment, contract: active_contract))
      invoice_finished = create(:invoice, payment: create(:payment, contract: finished_contract))

      create(:invoice_commitment_note, invoice: invoice_active, commitment_note: note_active)
      create(:invoice_commitment_note, invoice: invoice_finished, commitment_note: note_finished)
    end

    describe ".in_execution" do
      it "includes notes linked to active contracts" do
        expect(described_class.in_execution).to include(note_active)
      end

      it "excludes notes linked to finished contracts" do
        expect(described_class.in_execution).not_to include(note_finished)
      end
    end

    describe ".finished" do
      it "includes notes linked to finished contracts" do
        expect(described_class.finished).to include(note_finished)
      end

      it "excludes notes linked to active contracts" do
        expect(described_class.finished).not_to include(note_active)
      end
    end

    describe ".search" do
      it "filters by document_number" do
        expect(described_class.search(note_active.document_number)).to include(note_active)
      end

      it "filters by source_number" do
        expect(described_class.search(note_active.source_number)).to include(note_active)
      end
    end
  end

  describe "#remaining_value" do
    let(:commitment_note) { create(:commitment_note, commited_value: 1000) }

    it "subtracts reserved_value from commited_value" do
      allow(commitment_note).to receive(:reserved_value).and_return(Money.from_amount(300))
      expect(commitment_note.remaining_value).to eq(Money.from_amount(700))
    end
  end

  describe "#to_label" do
    let(:commitment_note) do
      create(:commitment_note, document_number: "DOC123", source_number: "SRC456", commited_value: 1000)
    end

    it "returns a formatted string" do
      expect(commitment_note.to_label).to include("DOC123.SRC456")
    end
  end
end
