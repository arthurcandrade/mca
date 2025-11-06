require 'rails_helper'

RSpec.describe "Invoices", type: :request do
  let(:supplier) { create(:supplier) }
  let(:contract) { create(:contract, supplier: supplier) }
  let(:payment) { create(:payment, contract: contract) }
  let(:invoice) { create(:invoice, payment: payment) }

  describe "GET /suppliers/:supplier_id/contracts/:contract_id/payments/:payment_id/invoices/:id" do
    it "returns http success" do
      get supplier_contract_payment_invoice_path(supplier, contract, payment, invoice)
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /suppliers/:supplier_id/contracts/:contract_id/payments/:payment_id/invoices/new" do
    it "returns http success" do
      get new_supplier_contract_payment_invoice_path(supplier, contract, payment)
      expect(response).to have_http_status(:success)
    end
  end

  describe "POST /suppliers/:supplier_id/contracts/:contract_id/payments/:payment_id/invoices" do
    it "creates invoice" do
      post supplier_contract_payment_invoices_path(supplier, contract, payment), params: { invoice: { invoice_number: 123, start_date: Date.current, end_date: Date.current + 1.month, paid_value: 1000 } }
      expect(response).to have_http_status(:redirect)
    end
  end

end
