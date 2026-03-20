# frozen_string_literal: true

require "rails_helper"

RSpec.describe "CommitmentNotes", type: :request do
  let(:user) { create(:user) }
  let!(:note) { create(:commitment_note, document_number: "NOTE-123") }

  before do
    sign_in user
  end

  describe "GET /commitment_notes" do
    it "returns a successful response and renders correctly" do
      get commitment_notes_path
      expect(response).to have_http_status(:success)
      expect(response.body).to include(note.document_number)
    end
  end
end
