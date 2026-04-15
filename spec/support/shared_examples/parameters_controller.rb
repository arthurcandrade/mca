# frozen_string_literal: true

require "rails_helper"

RSpec.shared_examples "a parameters controller" do
  let(:admin) { create(:user) }
  let(:model_name) { described_class.controller_name.singularize }
  let(:model_class) { model_name.classify.constantize }
  let(:valid_attributes) { { name: "New Unique Name" } }
  let!(:record) { create(model_name.to_sym, active: true) }

  before do
    admin.roles << create(:role, slug: "admin") unless admin.role?("admin")
    sign_in admin
  end

  describe "GET #index" do
    it "returns a success response" do
      get send("#{described_class.controller_name}_path")
      expect(response).to be_successful
    end
  end

  describe "POST #create" do
    context "with valid params" do
      it "creates a new record" do
        expect do
          post send("#{described_class.controller_name}_path"),
               params: { model_name => valid_attributes },
               as: :turbo_stream
        end.to change(model_class, :count).by(1)
      end
    end

    context "with invalid params" do
      it "does not create a new record" do
        expect do
          post send("#{described_class.controller_name}_path"),
               params: { model_name => { name: "" } },
               as: :turbo_stream
        end.not_to change(model_class, :count)
      end
    end
  end

  describe "PATCH #update" do
    it "updates the record" do
      patch send("#{model_name}_path", record),
            params: { model_name => { name: "Updated Name" } },
            as: :turbo_stream
      expect(record.reload.name).to eq("Updated Name")
    end
  end

  describe "PATCH #toggle_active" do
    it "toggles the active status" do
      expect do
        patch send("toggle_active_#{model_name}_path", record),
              as: :turbo_stream
      end.to change { record.reload.active }.from(true).to(false)
    end
  end
end
