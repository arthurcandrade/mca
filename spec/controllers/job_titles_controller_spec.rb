require 'rails_helper'

RSpec.describe JobTitlesController, type: :controller do
  describe 'PATCH #reactivate' do
    let(:job_title) { create(:job_title, active: false) }

    it 'updates the active status to true and renders turbo_stream' do
      patch :reactivate, params: { id: job_title.id }, format: :turbo_stream

      expect(job_title.reload.active).to be true
      expect(response).to have_http_status(:success)
      expect(response.media_type).to eq Mime[:turbo_stream]
    end
  end

  describe 'PATCH #deactivate' do
    let(:job_title) { create(:job_title, active: true) }

    it 'updates the active status to false and renders turbo_stream' do
      patch :deactivate, params: { id: job_title.id }, format: :turbo_stream

      expect(job_title.reload.active).to be false
      expect(response).to have_http_status(:success)
      expect(response.media_type).to eq Mime[:turbo_stream]
    end
  end
end
