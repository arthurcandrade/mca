# frozen_string_literal: true

require "rails_helper"

RSpec.describe "SupplierContacts", type: :request do
  let(:user) { create(:user) }
  let(:supplier) { create(:supplier) }
  let(:supplier_contact) { create(:supplier_contact, supplier: supplier) }

  before do
    user.roles << create(:role, slug: "manager")
    sign_in user
  end

  describe "GET /suppliers/:supplier_id/supplier_contacts" do
    it "renders a successful response" do
      get supplier_supplier_contacts_path(supplier)
      expect(response).to be_successful
    end
  end

  describe "POST /create" do
    context "with valid parameters" do
      let(:valid_attributes) { attributes_for(:supplier_contact) }

      it "creates a new SupplierContact" do
        expect do
          post supplier_supplier_contacts_path(supplier),
               params: { supplier_contact: valid_attributes },
               as: :turbo_stream
        end.to change(SupplierContact, :count).by(1)
      end
    end
  end

  describe "DELETE /destroy" do
    it "destroys the requested contact" do
      supplier_contact # create it
      expect do
        delete supplier_supplier_contact_path(supplier, supplier_contact)
      end.to change(SupplierContact, :count).by(-1)
    end
  end
end
