# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Contracts", type: :request do
  let(:user) { create(:user) }
  let!(:active_contract) do
    create(:contract, object_name: "Active Contract", start_date: 1.month.ago, end_date: 4.months.from_now)
  end
  let!(:finished_contract) do
    create(:contract, object_name: "Finished Contract", start_date: 2.months.ago, end_date: 1.month.ago)
  end
  let!(:expiring_contract) do
    create(:contract, object_name: "Expiring Contract", start_date: 1.year.ago, end_date: 30.days.from_now)
  end
  let!(:future_contract) do
    create(:contract, object_name: "Future Contract", start_date: 1.month.from_now, end_date: 45.days.from_now)
  end

  before do
    sign_in user
  end

  describe "GET /contracts" do
    it "returns a successful response" do
      get contracts_path
      expect(response).to have_http_status(:success)
    end

    it "filters by search query" do
      get contracts_path, params: { q: active_contract.object_name }
      expect(response.body).to include(active_contract.object_name)
      expect(response.body).not_to include(finished_contract.object_name)
    end

    it "filters by status (in_execution)" do
      get contracts_path, params: { status: "in_execution" }
      expect(response.body).to include(active_contract.object_name)
      expect(response.body).to include(expiring_contract.object_name)
      expect(response.body).not_to include(finished_contract.object_name, future_contract.object_name)
    end

    it "filters by status (expiring)" do
      get contracts_path, params: { status: "expiring" }
      expect(response.body).to include(expiring_contract.object_name)
      expect(response.body).not_to include(active_contract.object_name, finished_contract.object_name, future_contract.object_name)
    end

    it "filters by status (finished)" do
      get contracts_path, params: { status: "finished" }
      expect(response.body).to include(finished_contract.object_name)
      expect(response.body).not_to include(active_contract.object_name, expiring_contract.object_name)
    end
  end
end
