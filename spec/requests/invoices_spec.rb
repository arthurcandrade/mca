require 'rails_helper'

RSpec.describe "Invoices", type: :request do
  let(:supplier) { create(:supplier) }
  let(:contract) { create(:contract, supplier: supplier) }
  let(:payment) { create(:payment, contract: contract) }

  describe "GET /suppliers/:supplier_id/contracts/:contract_id/payments/:payment_id/invoices/new" do
    it "returns http success" do
      get new_supplier_contract_payment_invoice_path(supplier, contract, payment)
      expect(response).to have_http_status(:success)
    end
  end

  describe "POST /suppliers/:supplier_id/contracts/:contract_id/payments/:payment_id/invoices" do
    context "with valid parameters" do
      let(:valid_attributes) { attributes_for(:invoice) }



      it "creates a new Invoice" do
        expect {
          post supplier_contract_payment_invoices_path(supplier, contract, payment), params: { invoice: valid_attributes }
        }.to change(Invoice, :count).by(1)
      end

      it "redirects to the payment page" do
        post supplier_contract_payment_invoices_path(supplier, contract, payment), params: { invoice: valid_attributes }
        expect(response).to redirect_to([ supplier, contract, payment ])
      end
    end

    context "with invalid parameters" do
      let(:invalid_attributes) { attributes_for(:invoice, invoice_number: nil) }

      it "does not create a new Invoice" do
        expect {
          post supplier_contract_payment_invoices_path(supplier, contract, payment), params: { invoice: invalid_attributes }
        }.to change(Invoice, :count).by(0)
      end
    end
  end
end
