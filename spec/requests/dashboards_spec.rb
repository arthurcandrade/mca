# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Dashboards", type: :request do
  let(:user) { create(:user) }

  before { sign_in user }

  describe "GET / (root)" do
    it "returns a successful response" do
      get root_path
      expect(response).to have_http_status(:success)
    end

    it "renders the dashboard show template" do
      get root_path
      expect(response.body).to include("Página Inicial")
    end
  end

  describe "GET /dashboards/active_contracts" do
    it "returns a successful response" do
      get dashboards_active_contracts_path
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /dashboards/expiring_contracts" do
    it "returns a successful response" do
      get dashboards_expiring_contracts_path
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /dashboards/new_contracts" do
    it "returns a successful response" do
      get dashboards_new_contracts_path
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /dashboards/plannings" do
    it "returns a successful response" do
      get dashboards_plannings_path
      expect(response).to have_http_status(:success)
    end
  end
end
