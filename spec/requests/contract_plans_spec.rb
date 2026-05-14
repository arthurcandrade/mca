# frozen_string_literal: true

require "rails_helper"

RSpec.describe "ContractPlans", type: :request do
  let(:user) { create(:user) }
  let(:department) { create(:department, name: "Financeiro") }
  let(:other_department) { create(:department, name: "TI") }
  let!(:plan) { create(:contract_plan, department: department, pca_code: "123", pca_year: 2026, object_name: "Test PCA", status: :andamento) }
  let!(:other_plan) { create(:contract_plan, department: other_department, pca_code: "456", pca_year: 2026, object_name: "Other PCA", status: :arquivo) }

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
      expect(response.body).not_to include(other_plan.object_name)

      get contract_plans_path, params: { q: "NonExistent" }
      expect(response.body).not_to include(plan.object_name)
    end

    it "filters by department" do
      get contract_plans_path, params: { department_id: department.id }
      expect(response.body).to include(plan.object_name)
      expect(response.body).not_to include(other_plan.object_name)
    end

    it "filters by status" do
      get contract_plans_path, params: { status: "status_andamento" }
      expect(response.body).to include(plan.object_name)
      expect(response.body).not_to include(other_plan.object_name)
    end

    it "filters by year" do
      get contract_plans_path, params: { pca_year: 2026 }
      expect(response.body).to include(plan.object_name)
      expect(response.body).to include(other_plan.object_name)
    end
  end
end
