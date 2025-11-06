require 'rails_helper'

RSpec.describe "CommitmentNotes", type: :request do
  let(:commitment_note) { create(:commitment_note) }

  describe "GET /commitment_notes" do
    it "returns http success" do
      get commitment_notes_path
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /commitment_notes/:id" do
    it "returns http success" do
      get commitment_note_path(commitment_note)
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /commitment_notes/new" do
    it "returns http success" do
      get new_commitment_note_path
      expect(response).to have_http_status(:success)
    end
  end

  describe "POST /commitment_notes" do
    it "creates commitment_note" do
      post commitment_notes_path, params: { commitment_note: { document_number: "123", commited_value: 1000, source_number: "SRC", action_identifier: "ACT", expense_nature: "NAT" } }
      expect(response).to have_http_status(:redirect)
    end
  end

end
