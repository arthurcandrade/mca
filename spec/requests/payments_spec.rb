require 'rails_helper'

RSpec.describe "Payments", type: :request do
  let(:supplier) { create(:supplier) }
  let(:contract) { create(:contract, supplier: supplier) }
  let(:commitment_note) { create(:commitment_note) }

  describe "GET /suppliers/:supplier_id/contracts/:contract_id/payments/new" do
    it "returns http success" do
      get new_supplier_contract_payment_path(supplier, contract)
      expect(response).to have_http_status(:success)
    end
  end

  describe "POST /suppliers/:supplier_id/contracts/:contract_id/payments" do
    context "with valid parameters" do
      let(:valid_attributes) { { commitment_note_id: commitment_note.id } }

      it "creates a new Payment" do
        expect {
          post supplier_contract_payments_path(supplier, contract), params: { payment: valid_attributes }
        }.to change(Payment, :count).by(1)
      end

      it "redirects to the payment page" do
        post supplier_contract_payments_path(supplier, contract), params: { payment: valid_attributes }
        expect(response).to redirect_to([ supplier, contract, Payment.last ])
      end
    end
  end
end
