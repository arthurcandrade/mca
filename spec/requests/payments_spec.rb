require 'rails_helper'

RSpec.describe "Payments", type: :request do
  let(:supplier) { create(:supplier) }
  let(:contract) { create(:contract, supplier: supplier) }
  let(:payment) { create(:payment, contract: contract) }

  describe "GET /suppliers/:supplier_id/contracts/:contract_id/payments/:id" do
    it "returns http success" do
      get supplier_contract_payment_path(supplier, contract, payment)
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /suppliers/:supplier_id/contracts/:contract_id/payments/new" do
    it "returns http success" do
      get new_supplier_contract_payment_path(supplier, contract)
      expect(response).to have_http_status(:success)
    end
  end

  describe "POST /suppliers/:supplier_id/contracts/:contract_id/payments" do
    it "creates payment" do
      commitment_note = create(:commitment_note)
      post supplier_contract_payments_path(supplier, contract), params: { payment: { commitment_note_id: commitment_note.id } }
      expect(response).to have_http_status(:redirect)
    end
  end
end
