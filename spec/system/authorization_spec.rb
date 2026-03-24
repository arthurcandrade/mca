# frozen_string_literal: true

require "rails_helper"

# rubocop:disable RSpec/MultipleMemoizedHelpers
RSpec.describe "UI Authorization", type: :system do
  include Devise::Test::IntegrationHelpers

  let(:analyst_role) { create(:role, :analyst) }
  let(:manager_role) { create(:role, :manager) }
  let(:admin_role) { create(:role, :admin) }

  let(:analyst) { create(:user).tap { |u| u.roles << analyst_role } }
  let(:manager) { create(:user).tap { |u| u.roles << manager_role } }
  let(:admin) { create(:user).tap { |u| u.roles << admin_role } }

  before do
    driven_by(:rack_test)
  end

  describe "Header navigation" do
    it "shows Usuários, Colaboradores, Parâmetros do Sistema and Auditoria de Logs for Admin", :aggregate_failures do
      sign_in admin
      visit root_path

      expect(page).to have_content("Parâmetros do Sistema")
      expect(page).to have_content("Usuários")
      expect(page).to have_content("Colaboradores")
      expect(page).to have_content("Auditoria de Logs")
    end

    it "shows Usuários, Colaboradores and Parâmetros do Sistema but hides Auditoria de Logs for Manager", :aggregate_failures do
      sign_in manager
      visit root_path

      expect(page).to have_content("Parâmetros do Sistema")
      expect(page).to have_content("Usuários")
      expect(page).to have_content("Colaboradores")
      expect(page).to have_no_content("Auditoria de Logs")
    end

    it "shows Colaboradores but hides Usuários, Parâmetros do Sistema and Auditoria de Logs for Analyst", :aggregate_failures do
      sign_in analyst
      visit root_path
      expect(page).to have_current_path(root_path)

      expect(page).to have_content("Colaboradores")
      expect(page).to have_no_content("Parâmetros do Sistema")
      expect(page).to have_no_content("Usuários")
      expect(page).to have_no_content("Auditoria de Logs")
    end
  end
end
# rubocop:enable RSpec/MultipleMemoizedHelpers
