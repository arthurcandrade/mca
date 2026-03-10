require 'rails_helper'

RSpec.describe FinancialResourceTypesController, type: :controller do
  include Devise::Test::ControllerHelpers

  let(:admin_role) { create(:role, slug: 'admin') }
  let(:admin_user) { create(:user).tap { |u| u.roles << admin_role } }

  before do
    sign_in admin_user
  end

  describe 'PATCH #reactivate' do
    let(:financial_resource_type) { create(:financial_resource_type, active: false) }

    it 'updates the active status to true and renders turbo_stream' do
      patch :reactivate, params: { id: financial_resource_type.id }, format: :turbo_stream

      expect(financial_resource_type.reload.active).to be true
      expect(response).to have_http_status(:success)
      expect(response.media_type).to eq Mime[:turbo_stream]
    end

    it 'updates the active status to true and redirects for html' do
      patch :reactivate, params: { id: financial_resource_type.id }

      expect(financial_resource_type.reload.active).to be true
      expect(response).to redirect_to(parameters_path)
      expect(flash[:notice]).to eq 'Tipo de Recurso Financeiro reativado com sucesso.'
    end
  end

  describe 'PATCH #deactivate' do
    let(:financial_resource_type) { create(:financial_resource_type, active: true) }

    it 'updates the active status to false and renders turbo_stream' do
      patch :deactivate, params: { id: financial_resource_type.id }, format: :turbo_stream

      expect(financial_resource_type.reload.active).to be false
      expect(response).to have_http_status(:success)
      expect(response.media_type).to eq Mime[:turbo_stream]
    end
  end
end
