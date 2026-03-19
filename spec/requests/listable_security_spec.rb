require 'rails_helper'

RSpec.describe "Listable Security", type: :request do
  let(:user) { create(:user) }

  before do
    sign_in user
  end

  describe "Dangerous Send protection" do
    it "does not execute unauthorized methods via status parameter" do
      # We check that a random method that exists on Relation but is NOT in the allowlist
      # is NOT called via send.
      expect_any_instance_of(ActiveRecord::Relation).not_to receive(:delete_all)
      get contracts_path, params: { status: "delete_all" }
    end

    it "allows whitelisted status methods" do
      # 'active' is a common scope we've been using.
      # We just check the request is successful and doesn't crash.
      get contracts_path, params: { status: "active" }
      expect(response).to have_http_status(:ok)
    end
  end
end
