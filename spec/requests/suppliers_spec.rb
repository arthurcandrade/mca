require 'rails_helper'

RSpec.describe "Suppliers", type: :request do
  describe "GET /suppliers" do
    it "returns http success" do
      get suppliers_path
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
    context "with valid parameters" do
      let(:valid_attributes) { attributes_for(:supplier) }

      it "creates a new Supplier" do
        expect {
          post suppliers_path, params: { supplier: valid_attributes }
        }.to change(Supplier, :count).by(1)
      end

      it "redirects to the created supplier" do
        post suppliers_path, params: { supplier: valid_attributes }
        expect(response).to redirect_to(supplier_url(Supplier.last))
      end
    end

    context "with invalid parameters" do
      let(:invalid_attributes) { attributes_for(:supplier, name: nil) }

      it "does not create a new Supplier" do
        expect {
          post suppliers_path, params: { supplier: invalid_attributes }
        }.to change(Supplier, :count).by(0)
      end
    end
  end
end
