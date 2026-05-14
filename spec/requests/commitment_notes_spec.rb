# frozen_string_literal: true

require "rails_helper"

RSpec.describe "CommitmentNotes", type: :request do
  let(:user) { create(:user) }
  let(:note) { create(:commitment_note, document_number: "NOTE-123") }

  before do
    create(:assignment, user: user, role: create(:role, slug: "admin"))
    sign_in user
  end

  describe "POST /commitment_notes" do
    let(:contract) { create(:contract) }
    let(:valid_params) do
      {
        commitment_note: {
          contract_id: contract.id,
          document_number: "2026NE000123",
          process: "123456",
          commited_value_cents: 150_050,
          commited_value_currency: "BRL",
          source_number: "FONTE-001",
          action_identifier: "ACAO-X",
          expense_nature: "339030",
          nature_description: "Material de Consumo",
          financial_resource_type: "custeio",
          reference: "REF-TEST",
          compressed_allocation: "DOT-123"
        }
      }
    end

    it "creates a new commitment note" do
      expect do
        post commitment_notes_path, params: valid_params
      end.to change(CommitmentNote, :count).by(1)
    end

    it "redirects and contains the document number" do
      post commitment_notes_path, params: valid_params
      expect(response).to redirect_to(CommitmentNote.last)
      follow_redirect!
      expect(response.body).to include("2026NE000123")
    end

    it "persists all fields correctly", :aggregate_failures do
      post commitment_notes_path, params: valid_params
      note_record = CommitmentNote.last
      expect(note_record.commited_value.to_f).to eq(1500.50)
      expect(note_record.expense_nature).to eq("339030")
      expect(note_record.reference).to eq("REF-TEST")
      expect(note_record.compressed_allocation).to eq("DOT-123")
    end
  end

  describe "GET /commitment_notes" do
    let!(:active_contract) { create(:contract, object_name: "Active", start_date: 1.month.ago, end_date: 4.months.from_now) }
    let!(:expiring_contract) { create(:contract, object_name: "Expiring", start_date: 1.year.ago, end_date: 30.days.from_now) }
    let!(:finished_contract) { create(:contract, object_name: "Finished", start_date: 2.months.ago, end_date: 1.month.ago) }

    let!(:note_active) { create(:commitment_note, contract: active_contract, document_number: "NOTE-ACTIVE") }
    let!(:note_expiring) { create(:commitment_note, contract: expiring_contract, document_number: "NOTE-EXPIRING") }
    let!(:note_finished) { create(:commitment_note, contract: finished_contract, document_number: "NOTE-FINISHED") }

    it "filters by status (in_execution)" do
      get commitment_notes_path, params: { status: "in_execution" }
      expect(response.body).to include(note_active.document_number, note_expiring.document_number)
      expect(response.body).not_to include(note_finished.document_number)
    end

    it "filters by status (expiring)" do
      get commitment_notes_path, params: { status: "expiring" }
      expect(response.body).to include(note_expiring.document_number)
      expect(response.body).not_to include(note_active.document_number, note_finished.document_number)
    end

    it "filters by status (finished)" do
      get commitment_notes_path, params: { status: "finished" }
      expect(response.body).to include(note_finished.document_number)
      expect(response.body).not_to include(note_active.document_number, note_expiring.document_number)
    end
  end
end
