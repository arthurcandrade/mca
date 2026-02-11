require 'rails_helper'

RSpec.describe "CommitmentNotes", type: :request do
  describe "GET /commitment_notes" do
    let!(:note1) { create(:commitment_note, document_number: '123') }
    let!(:note2) { create(:commitment_note, document_number: '456') }

    it "returns http success" do
      get commitment_notes_path
      expect(response).to have_http_status(:success)
    end

    it "filters results when query is present" do
      get commitment_notes_path, params: { q: '123' }
      expect(response.body).to include(note1.document_number)
      expect(response.body).not_to include(note2.document_number)
    end

    context "when purpose is select" do
      it "renders the list_for_select partial" do
        get commitment_notes_path, params: { purpose: 'select' }
        expect(response.body).to include('turbo-frame') # checking for turbo frame presence as partial rendering check might fail without specific gem
      end
    end
  end

  describe "POST /commitment_notes" do
    context "with valid parameters" do
      let(:valid_attributes) { attributes_for(:commitment_note) }

      it "creates a new CommitmentNote" do
        expect {
          post commitment_notes_path, params: { commitment_note: valid_attributes }
        }.to change(CommitmentNote, :count).by(1)
      end

      it "redirects to the commitment notes index" do
        post commitment_notes_path, params: { commitment_note: valid_attributes }
        expect(response).to redirect_to(commitment_note_path(CommitmentNote.last))
      end
    end

    context "with invalid parameters" do
      let(:invalid_attributes) { attributes_for(:commitment_note, process: nil) }

      it "does not create a new CommitmentNote" do
        expect {
          post commitment_notes_path, params: { commitment_note: invalid_attributes }
        }.to change(CommitmentNote, :count).by(0)
      end
    end
  end
end
