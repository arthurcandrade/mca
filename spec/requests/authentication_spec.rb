# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Authentication", :skip_auth, type: :request do
  let(:user) { create(:user) }

  describe "POST /users/sign_in" do
    it "authenticates the user and redirects to root" do
      post user_session_path, params: { user: { email: user.email, password: user.password } }
      expect(response).to redirect_to(root_path)
    end

    it "fails authentication with invalid password" do
      post user_session_path, params: { user: { email: user.email, password: "wrongpassword" } }
      expect(response).to have_http_status(:unprocessable_content)
    end
  end

  describe "DELETE /users/sign_out" do
    it "logs out the user and redirects" do
      sign_in user
      delete destroy_user_session_path
      expect(response).to redirect_to(root_path)
    end
  end
end
