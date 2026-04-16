# frozen_string_literal: true

require "rails_helper"

RSpec.describe "TeamMembers", type: :request do
  let(:admin) { create(:user) }
  let(:analyst) { create(:user) }

  before do
    create(:assignment, user: admin, role: create(:role, slug: "admin"))
    create(:assignment, user: analyst, role: create(:role, slug: "analyst"))
  end

  describe "GET /team_members" do
    context "when admin" do
      before { sign_in admin }

      it "returns http success" do
        get team_members_path
        expect(response).to have_http_status(:success)
      end
    end

    context "when analyst" do
      before { sign_in analyst }

      it "redirects to root path (unauthorized)" do
        get team_members_path
        expect(response).to redirect_to(root_path)
      end

      it "returns http success for autocomplete (purpose=select)" do
        get team_members_path(purpose: "select", frame_id: "test")
        expect(response).to have_http_status(:success)
      end
    end
  end
end
