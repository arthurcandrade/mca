# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Suppliers", type: :request do
  let(:user) { create(:user) }
  let!(:supplier) { create(:supplier, name: "Test Supplier") }

  before do
    sign_in user
  end

  describe "GET /suppliers" do
    it "returns a successful response and renders correctly" do
      get suppliers_path
      expect(response).to have_http_status(:success)
      expect(response.body).to include("Test Supplier")
    end
  end
end
