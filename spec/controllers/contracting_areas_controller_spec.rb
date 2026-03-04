require 'rails_helper'

RSpec.describe ContractingAreasController, type: :controller do
  describe 'PATCH #reactivate' do
    let(:contracting_area) { create(:contracting_area, active: false) }

    it 'updates the active status to true and renders turbo_stream' do
      patch :reactivate, params: { id: contracting_area.id }, format: :turbo_stream

      expect(contracting_area.reload.active).to be true
      expect(response).to have_http_status(:success)
      expect(response.media_type).to eq Mime[:turbo_stream]
    end

    it 'updates the active status to true and redirects for html' do
      patch :reactivate, params: { id: contracting_area.id }

      expect(contracting_area.reload.active).to be true
      expect(response).to redirect_to(parameters_path)
      expect(flash[:notice]).to eq 'Departamento reativado com sucesso.'
    end
  end

  describe 'PATCH #deactivate' do
    let(:contracting_area) { create(:contracting_area, active: true) }

    it 'updates the active status to false and renders turbo_stream' do
      patch :deactivate, params: { id: contracting_area.id }, format: :turbo_stream

      expect(contracting_area.reload.active).to be false
      expect(response).to have_http_status(:success)
      expect(response.media_type).to eq Mime[:turbo_stream]
    end
  end
end
