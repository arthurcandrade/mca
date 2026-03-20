# frozen_string_literal: true

require "rails_helper"

RSpec.describe DepartmentsController, type: :controller do
  include Devise::Test::ControllerHelpers

  let(:admin_role) { create(:role, :admin) }
  let(:admin_user) { create(:user).tap { |u| u.roles << admin_role } }

  before do
    sign_in admin_user
  end

  describe "PATCH #toggle_active" do
    let(:department) { create(:department, active: true) }

    it "toggles the active status to false and renders turbo_stream" do
      patch :toggle_active, params: { id: department.id }, format: :turbo_stream

      expect(department.reload.active).to be false
      expect(response).to have_http_status(:success)
      expect(response.media_type).to eq Mime[:turbo_stream]
    end

    it "toggles the active status to false and redirects for html" do
      patch :toggle_active, params: { id: department.id }

      expect(department.reload.active).to be false
      expect(response).to redirect_to(parameters_path)
      expect(flash[:notice]).to eq "Departamento desativado com sucesso."
    end

    it "toggles back to true" do
      department.update!(active: false)
      patch :toggle_active, params: { id: department.id }

      expect(department.reload.active).to be true
      expect(flash[:notice]).to eq "Departamento ativado com sucesso."
    end
  end
end
