# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Profiles", type: :request do
  let(:user) { create(:user) }

  before { sign_in user }

  describe "GET /profile" do
    it "renders a successful response" do
      get profile_path
      expect(response).to be_successful
    end
  end

  describe "PATCH /profile" do
    context "with valid parameters" do
      it "updates the user name" do
        patch profile_path, params: { user: { name: "New Name" } }
        expect(user.reload.name).to eq("New Name")
        expect(response).to redirect_to(profile_path)
      end

      it "updates the password when provided" do
        patch profile_path, params: {
          user: {
            name: user.name,
            password: "newpassword123",
            password_confirmation: "newpassword123",
            current_password: user.password
          }
        }
        expect(response).to redirect_to(profile_path)
      end
    end
  end
end
