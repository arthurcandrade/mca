require 'rails_helper'

RSpec.describe "Suppliers", type: :request do
  let(:supplier) { create(:supplier) }

  describe "GET /suppliers" do
    it "returns http success" do
      get suppliers_path
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /suppliers/:id" do
    it "returns http success" do
      get supplier_path(supplier)
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /suppliers/new" do
    it "returns http success" do
      get new_supplier_path
      expect(response).to have_http_status(:success)
    end
  end

  describe "POST /suppliers" do
    it "creates supplier" do
      post suppliers_path, params: { supplier: { name: "Test", trade: "Test", document_identifier: "11222333000181" } }
      expect(response).to have_http_status(:redirect)
    end
  end

  describe "GET /suppliers/:id/edit" do
    it "returns http success" do
      get edit_supplier_path(supplier)
      expect(response).to have_http_status(:success)
    end
  end

end
