# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Invoices", type: :request do
  let(:user) { create(:user) }
  let(:supplier) { create(:supplier) }
  let(:contract) { create(:contract, supplier: supplier) }
  let(:payment) { create(:payment, contract: contract) }
  let(:invoice) { create(:invoice, payment: payment) }

  before do
    user.roles << create(:role, slug: "manager")
    sign_in user
  end

  describe "GET /suppliers/:supplier_id/contracts/:contract_id/payments/:payment_id/invoices" do
    it "renders a successful response" do
      get supplier_contract_payment_invoices_path(supplier, contract, payment)
      expect(response).to be_successful
    end
  end

  describe "POST /create" do
    context "with valid parameters" do
      let(:commitment_note) { create(:commitment_note) }
      let(:valid_attributes) do
        attributes_for(:invoice).merge(
          reference_month: "janeiro",
          invoice_commitment_notes_attributes: [
            { commitment_note_id: commitment_note.id, used_value: 100 }
          ]
        )
      end

      it "creates a new Invoice" do
        expect do
          post supplier_contract_payment_invoices_path(supplier, contract, payment),
               params: { invoice: valid_attributes }
        end.to change(Invoice, :count).by(1)
      end
    end
  end

  describe "DELETE /destroy" do
    it "destroys the requested invoice" do
      invoice # create it
      expect do
        delete supplier_contract_payment_invoice_path(supplier, contract, payment, invoice)
      end.to change(Invoice, :count).by(-1)
    end
  end
end
