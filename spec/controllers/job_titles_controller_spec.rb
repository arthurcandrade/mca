# frozen_string_literal: true

require "rails_helper"

RSpec.describe JobTitlesController, type: :controller do
  include Devise::Test::ControllerHelpers

  let(:admin_role) { create(:role, :admin) }
  let(:admin_user) { create(:user).tap { |u| u.roles << admin_role } }

  before do
    sign_in admin_user
  end

  describe "PATCH #toggle_active" do
    let(:job_title) { create(:job_title, active: true) }

    it "toggles the active status to false and renders turbo_stream" do
      patch :toggle_active, params: { id: job_title.id }, format: :turbo_stream

      expect(job_title.reload.active).to be false
      expect(response).to have_http_status(:success)
      expect(response.media_type).to eq Mime[:turbo_stream]
    end

    it "toggles the active status to false and redirects for html" do
      patch :toggle_active, params: { id: job_title.id }

      expect(job_title.reload.active).to be false
      expect(response).to redirect_to(parameters_path)
      expect(flash[:notice]).to eq "Cargo desativado com sucesso."
    end
  end
end
