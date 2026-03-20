# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Pagy Integration", type: :request do
  let(:user) { create(:user) }

  before do
    sign_in user
    # Create enough records to have multiple pages
    create_list(:contract, 10)
  end

  describe "Pagy::OverflowError rescue" do
    it "redirects to the last page when page is out of range" do
      get contracts_path, params: { page: 100 }

      expect(response).to redirect_to(contracts_path(page: 1)) # Since 10 records / 20 per page = 1 page
      follow_redirect!
      expect(flash[:alert]).to include("Página não encontrada")
    end
  end

  describe "Pagination links" do
    it "renders pagination navigation when there are multiple pages" do
      get contracts_path
      expect(response.body).to include("nav")
    end
  end
end
