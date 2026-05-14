# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Users request", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:users) do
    {
      analyst: create(:user).tap { |u| u.roles << create(:role, :analyst) },
      manager: create(:user).tap { |u| u.roles << create(:role, :manager) },
      admin: create(:user).tap { |u| u.roles << create(:role, :admin) }
    }
  end

  let(:target_user) { create(:user, active: true) }

  describe "GET /index" do
    it "redirects analyst to root" do
      sign_in users[:analyst]
      get users_path
      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to eq("Você não tem permissão para realizar esta ação.")
    end

    it "allows manager to index" do
      sign_in users[:manager]
      get users_path
      expect(response).to be_successful
    end

    it "allows admin to index" do
      sign_in users[:admin]
      get users_path
      expect(response).to be_successful
    end
  end

  describe "PATCH /activate" do
    it "redirects manager" do
      sign_in users[:manager]
      patch activate_user_path(target_user)
      expect(response).to redirect_to(users_path)
    end

    it "allows admin to activate (HTML)" do
      sign_in users[:admin]
      target_user.update(active: false)
      patch activate_user_path(target_user)
      expect(response).to redirect_to(users_path)
      expect(target_user.reload.active).to be true
    end

    it "allows admin to activate (Turbo Stream)" do
      sign_in users[:admin]
      target_user.update(active: false)
      patch activate_user_path(target_user, format: :turbo_stream)

      expect(response).to have_http_status(:success)
      expect(response.media_type).to eq("text/vnd.turbo-stream.html")
      expect(target_user.reload.active).to be true
    end

    it "returns correct Turbo Stream tags on activation" do
      sign_in users[:admin]
      target_user.update(active: false)
      patch activate_user_path(target_user, format: :turbo_stream)

      expect(response.body).to include("turbo-stream")
      expect(response.body).to include("replace")
      expect(response.body).to include("flash-messages")
    end
  end

  describe "PATCH /deactivate" do
    it "allows admin to deactivate other user (HTML)" do
      sign_in users[:admin]
      patch deactivate_user_path(target_user)
      expect(response).to redirect_to(users_path)
      expect(target_user.reload.active).to be false
    end

    it "allows admin to deactivate other user (Turbo Stream)" do
      sign_in users[:admin]
      patch deactivate_user_path(target_user, format: :turbo_stream)
      expect(response).to have_http_status(:success)
      expect(response.media_type).to eq("text/vnd.turbo-stream.html")
      expect(target_user.reload.active).to be false
    end

    it "prevents admin from deactivating self" do
      sign_in users[:admin]
      patch deactivate_user_path(users[:admin])
      expect(response).to redirect_to(users_path)
      expect(users[:admin].reload.active).to be true
      expect(flash[:alert]).to eq("Você não pode desativar seu próprio usuário.")
    end
  end

  describe "PATCH /reset_password" do
    it "redirects manager" do
      sign_in users[:manager]
      patch reset_password_user_path(target_user)
      expect(response).to redirect_to(users_path)
    end

    it "allows admin to reset password to email prefix" do
      sign_in users[:admin]
      target_user.update(email: "joao.silva@tjgo.jus.br")
      patch reset_password_user_path(target_user)
      expect(response).to redirect_to(users_path)
      expect(flash[:notice]).to eq("Senha redefinida com sucesso para o padrão temporário (joao.silva).")
      # Testing authentication with the new password
      expect(target_user.reload.valid_password?("joao.silva")).to be true
    end
  end
end
