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

    context "with invalid parameters" do
      let(:invalid_attributes) { attributes_for(:supplier_contact, name: nil) }

      it "does not create a new SupplierContact" do
        expect do
          post supplier_supplier_contacts_path(supplier),
               params: { supplier_contact: invalid_attributes },
               as: :turbo_stream
        end.not_to change(SupplierContact, :count)
      end

      it "renders the index template with unprocessable_content status" do
        post supplier_supplier_contacts_path(supplier),
             params: { supplier_contact: invalid_attributes },
             as: :turbo_stream
        expect(response).to have_http_status(:unprocessable_content)
        expect(response.body).to include("Contatos de #{supplier.name}")
      end
    end
  end

  describe "PATCH /update" do
    let!(:contact_to_update) { create(:supplier_contact, supplier: supplier) }

    context "with valid parameters" do
      let(:new_attributes) { { name: "Updated Name" } }

      it "updates the requested contact" do
        patch supplier_supplier_contact_path(supplier, contact_to_update),
              params: { supplier_contact: new_attributes },
              as: :turbo_stream
        contact_to_update.reload
        expect(contact_to_update.name).to eq("Updated Name")
      end
    end

    context "with invalid parameters" do
      let(:invalid_attributes) { { name: nil } }

      it "does not update the requested contact" do
        original_name = contact_to_update.name
        patch supplier_supplier_contact_path(supplier, contact_to_update),
              params: { supplier_contact: invalid_attributes },
              as: :turbo_stream
        contact_to_update.reload
        expect(contact_to_update.name).to eq(original_name)
      end

      it "renders the index template with unprocessable_content status" do
        patch supplier_supplier_contact_path(supplier, contact_to_update),
              params: { supplier_contact: invalid_attributes },
              as: :turbo_stream
        expect(response).to have_http_status(:unprocessable_content)
        expect(response.body).to include("Contatos de #{supplier.name}")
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
