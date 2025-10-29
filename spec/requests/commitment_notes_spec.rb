require 'rails_helper'

RSpec.describe "CommitmentNotes", type: :request do
  describe "GET /show" do
    it "returns http success" do
      get "/commitment_notes/show"
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /new" do
    it "returns http success" do
      get "/commitment_notes/new"
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /create" do
    it "returns http success" do
      get "/commitment_notes/create"
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /edit" do
    it "returns http success" do
      get "/commitment_notes/edit"
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /update" do
    it "returns http success" do
      get "/commitment_notes/update"
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /destroy" do
    it "returns http success" do
      get "/commitment_notes/destroy"
      expect(response).to have_http_status(:success)
    end
  end

end
