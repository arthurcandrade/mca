# frozen_string_literal: true

require "rails_helper"

RSpec.describe "TeamMembers", type: :request do
  let(:user) { create(:user) }

  before do
    sign_in user
  end

  describe "GET /team_members" do
    it "returns http success" do
      get team_members_path
      expect(response).to have_http_status(:success)
    end
  end
end
