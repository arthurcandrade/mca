# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Payments", type: :request do
  let(:user) { create(:user) }
  let(:contract) { create(:contract) }
  let!(:payment1) { create(:payment, contract: contract, description: "PAY-001") }
  let!(:payment2) { create(:payment, contract: contract, description: "PAY-002") }

  before do
    sign_in user
  end

  describe "GET /payments" do
    it "returns a successful response" do
      get payments_path
      expect(response).to have_http_status(:success)
    end

    it "filters by search query" do
      get payments_path, params: { q: "PAY-001" }
      expect(response.body).to include("PAY-001")
      expect(response.body).not_to include("PAY-002")
    end

    it "filters by contract_id" do
      other_contract = create(:contract)
      create(:payment, contract: other_contract, description: "OTHER-PAY")

      get payments_path, params: { contract_id: contract.id }
      expect(response.body).to include("PAY-001")
      expect(response.body).not_to include("OTHER-PAY")
    end
  end
end
