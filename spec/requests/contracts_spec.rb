require 'rails_helper'

RSpec.describe "Contracts", type: :request do
  let(:supplier) { create(:supplier) }

  describe "GET /suppliers/:supplier_id/contracts/new" do
    it "returns http success" do
      get new_supplier_contract_path(supplier)
      expect(response).to have_http_status(:success)
    end
  end

  describe "POST /suppliers/:supplier_id/contracts" do
    context "with valid parameters" do
      let(:valid_attributes) { attributes_for(:contract) }

      it "creates a new Contract" do
        expect {
          post supplier_contracts_path(supplier), params: { contract: valid_attributes }
        }.to change(Contract, :count).by(1)
      end

      it "redirects to the supplier page" do
        post supplier_contracts_path(supplier), params: { contract: valid_attributes }
        expect(response).to redirect_to(supplier_contract_path(supplier, Contract.last))
      end
    end
  end
end
