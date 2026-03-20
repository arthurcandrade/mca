# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Listable Security", type: :request do
  let(:admin_role) { create(:role, :admin) }
  let(:user) { create(:user).tap { |u| u.roles << admin_role } }

  before do
    sign_in user
  end

  describe "Dangerous Send protection" do
    it "does not execute unauthorized methods via status parameter" do
      # Since we use case/when, an unauthorized method will simply be ignored
      # and not called via 'send'.
      expect_any_instance_of(ActiveRecord::Relation).not_to receive(:delete_all)
      get contracts_path, params: { status: "delete_all" }
    end

    it "allows permitted status methods" do
      get contracts_path, params: { status: "active" }
      expect(response).to have_http_status(:ok)
    end

    it "ignores unknown statuses safely" do
      get contracts_path, params: { status: "non_existent_method" }
      expect(response).to have_http_status(:ok)
    end
  end
end
