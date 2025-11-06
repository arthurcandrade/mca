require 'rails_helper'

RSpec.describe "Contracts", type: :request do
  let(:supplier) { create(:supplier) }
  let(:contract) { create(:contract, supplier: supplier) }

  describe "GET /suppliers/:supplier_id/contracts/:id" do
    it "returns http success" do
      get supplier_contract_path(supplier, contract)
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /suppliers/:supplier_id/contracts/new" do
    it "returns http success" do
      get new_supplier_contract_path(supplier)
      expect(response).to have_http_status(:success)
    end
  end

  describe "POST /suppliers/:supplier_id/contracts" do
    it "creates contract" do
      post supplier_contracts_path(supplier), params: { contract: { object_name: "Test", contract_type: "Test", start_date: Date.current, end_date: Date.current + 1.year, total_value: 1000, process: "TEST" } }
      expect(response).to have_http_status(:redirect)
    end
  end

  describe "GET /suppliers/:supplier_id/contracts/:id/edit" do
    it "returns http success" do
      get edit_supplier_contract_path(supplier, contract)
      expect(response).to have_http_status(:success)
    end
  end

end
