# frozen_string_literal: true

require "rails_helper"

RSpec.describe "UI Authorization", type: :system do
  include Devise::Test::IntegrationHelpers

  let(:analyst_role) { create(:role, :analyst) }
  let(:manager_role) { create(:role, :manager) }

  let(:analyst) { create(:user).tap { |u| u.roles << analyst_role } }
  let(:manager) { create(:user).tap { |u| u.roles << manager_role } }

  before do
    driven_by(:rack_test)
  end

  describe "Header navigation" do
    it "shows Gerenciar Usuários and Parâmetros for Manager" do
      sign_in manager
      visit root_path

      expect(page).to have_content("Parâmetros")
      expect(page).to have_content("Gerenciar Usuários")
    end

    it "hides Gerenciar Usuários and Parâmetros for Analyst" do
      sign_in analyst
      visit root_path
      expect(page).to have_current_path(root_path)

      expect(page).to have_no_content("Parâmetros")
      expect(page).to have_no_content("Gerenciar Usuários")
    end
  end
end
