# frozen_string_literal: true

require "rails_helper"

RSpec.describe "AuditLogs", type: :request do
  let(:admin_role) { create(:role, name: "Admin", slug: "admin") }
  let(:user_role) { create(:role, name: "User", slug: "user") }

  let(:admin) do
    user = create(:user)
    user.roles << admin_role
    user
  end

  let(:regular_user) do
    user = create(:user)
    user.roles << user_role
    user
  end

  describe "GET /audit_logs" do
    context "when user is an admin" do
      before do
        sign_in admin
      end

      it "allows access to the dashboard" do
        get audit_logs_path
        expect(response).to have_http_status(:success)
      end
    end

    context "when user is not an admin" do
      before do
        sign_in regular_user
      end

      it "redirects to root due to unauthorized access" do
        get audit_logs_path
        expect(response).to redirect_to(root_path)
        expect(flash[:alert]).to eq("Você não tem permissão para realizar esta ação.")
      end
    end
  end

  describe "POST /audit_logs/purge" do
    before do
      allow(Audit::RetentionManager).to receive(:prune_to_year)
    end

    context "when user is an admin" do
      before do
        sign_in admin
      end

      it "triggers the retention manager pruning" do
        post purge_audit_logs_path, params: { cutoff_year: 2020 }
        expect(Audit::RetentionManager).to have_received(:prune_to_year).with(2020)
        expect(response).to redirect_to(audit_logs_path)
      end
    end

    context "when user is not an admin" do
      before do
        sign_in regular_user
      end

      it "does not allow purge" do
        post purge_audit_logs_path, params: { cutoff_year: 2020 }
        expect(Audit::RetentionManager).not_to have_received(:prune_to_year)
        expect(response).to redirect_to(root_path)
      end
    end
  end
end
