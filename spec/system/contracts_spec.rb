# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Contracts Management", type: :system do
  include Devise::Test::IntegrationHelpers

  let(:manager_role) { Role.find_by(slug: "manager") || create(:role, name: "Gestor", slug: "manager") }
  let(:admin) do
    user = create(:user)
    user.roles << manager_role
    user
  end

  before do
    driven_by(:rack_test)
  end

  describe "Contract Index View" do
    it "displays contract types and additive term types correctly" do
      sign_in admin

      # Create a standard contract
      contract_1 = create(:contract, contract_type: :contrato_base, additive_term_type: nil,
                                     object_name: "Standard Contract", process: "1234/2024")

      # Create an additive contract
      contract_2 = create(:contract, contract_type: :aditivo_1, additive_term_type: :prorrogacao_vigencia,
                                     object_name: "Additive Contract", process: "5678/2024")

      visit contracts_path

      within "#contract_#{contract_1.id}" do
        expect(page).to have_content("Contrato Base")
        expect(page).to have_no_content("Prorrogação de Vigência")
      end

      within "#contract_#{contract_2.id}" do
        expect(page).to have_content("1º Termo Aditivo")
        expect(page).to have_content("Prorrogação de Vigência")
      end
    end
  end
end
