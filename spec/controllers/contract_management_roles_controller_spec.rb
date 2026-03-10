require 'rails_helper'

RSpec.describe ContractManagementRolesController, type: :controller do
  include Devise::Test::ControllerHelpers

  let(:admin_role) { create(:role, slug: 'admin') }
  let(:admin_user) { create(:user).tap { |u| u.roles << admin_role } }

  before do
    sign_in admin_user
  end

  describe 'PATCH #reactivate' do
    let(:contract_management_role) { create(:contract_management_role, active: false) }

    it 'updates the active status to true and renders turbo_stream' do
      patch :reactivate, params: { id: contract_management_role.id }, format: :turbo_stream

      expect(contract_management_role.reload.active).to be true
      expect(response).to have_http_status(:success)
      expect(response.media_type).to eq Mime[:turbo_stream]
    end
  end

  describe 'PATCH #deactivate' do
    let(:contract_management_role) { create(:contract_management_role, active: true) }

    it 'updates the active status to false and renders turbo_stream' do
      patch :deactivate, params: { id: contract_management_role.id }, format: :turbo_stream

      expect(contract_management_role.reload.active).to be false
      expect(response).to have_http_status(:success)
      expect(response.media_type).to eq Mime[:turbo_stream]
    end
  end
end
