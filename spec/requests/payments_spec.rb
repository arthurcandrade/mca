# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Payments", type: :request do
  let(:user) { create(:user) }
  let(:contract) { create(:contract) }
  let!(:first_payment) { create(:payment, contract: contract, description: "PAY-001") }
  let!(:second_payment) { create(:payment, contract: contract, description: "PAY-002") }

  before do
    sign_in user
  end

  describe "GET /payments" do
    it "returns a successful response" do
      get payments_path
      expect(response).to have_http_status(:success)
      expect(response.body).to include(first_payment.description)
    end

    it "filters by search query" do
      get payments_path, params: { q: first_payment.description }
      expect(response.body).to include(first_payment.description)
      expect(response.body).not_to include(second_payment.description)
    end

    it "filters by contract_id" do
      other_contract = create(:contract)
      create(:payment, contract: other_contract, description: "OTHER-PAY")

      get payments_path, params: { contract_id: contract.id }
      expect(response.body).to include(first_payment.description)
      expect(response.body).not_to include("OTHER-PAY")
    end
  end
end
