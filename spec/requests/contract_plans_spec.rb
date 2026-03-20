# frozen_string_literal: true

require "rails_helper"

RSpec.describe "ContractPlans", type: :request do
  let(:user) { create(:user) }
  let!(:plan) { create(:contract_plan, pca_code: "123", pca_year: "2026", object_name: "Test PCA") }

  before do
    sign_in user
  end

  describe "GET /contract_plans" do
    it "returns a successful response and renders correctly" do
      get contract_plans_path
      expect(response).to have_http_status(:success)
      expect(response.body).to include("#{plan.pca_code}/#{plan.pca_year}")
      expect(response.body).to include(plan.object_name)
    end

    it "filters by search query" do
      get contract_plans_path, params: { q: plan.object_name }
      expect(response.body).to include(plan.object_name)

      get contract_plans_path, params: { q: "NonExistent" }
      expect(response.body).not_to include(plan.object_name)
    end
  end
end
