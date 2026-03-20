# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Team Members Management", type: :system do
  include Devise::Test::IntegrationHelpers

  let(:manager_role) { Role.find_by(slug: "manager") || create(:role, name: "Gestor", slug: "manager") }
  let(:admin) do
    user = create(:user)
    user.roles << manager_role
    user
  end
  let!(:job_title) { create(:job_title, name: "Analista de Sistemas", active: true) }
  let!(:department) { create(:department, name: "Tecnologia", active: true) }

  describe "CRUD operations" do
    before do
      driven_by(:rack_test)
    end

    it "allows a user to create a new team member" do
      sign_in admin
      visit team_members_path

      click_link "Novo Colaborador"

      fill_in "Nome", with: "João Silva"
      fill_in "Matrícula", with: "MAT12345"
      fill_in "E-mail", with: "joao.silva@example.com"
      select "Analista de Sistemas", from: "team_member_job_title_id"
      select "Tecnologia", from: "team_member_department_id"

      click_button "Salvar Colaborador"

      expect(page).to have_content("Colaborador cadastrado com sucesso.")
      expect(page).to have_content("João Silva")
      expect(page).to have_content("MAT12345")
    end

    it "allows a user to edit an existing team member" do
      sign_in admin
      team_member = create(:team_member, name: "Maria Oliveira", registration: "MAT999")
      visit team_members_path

      within "#team_member_#{team_member.id}" do
        click_link "Editar"
      end

      fill_in "Nome", with: "Maria da Silva Oliveira"
      click_button "Salvar Colaborador"

      expect(page).to have_content("Colaborador atualizado com sucesso.")
      expect(page).to have_content("Maria da Silva Oliveira")
    end
  end

  describe "Activation toggling" do
    before do
      driven_by(:rack_test)
    end

    it "allows toggling a team member status without full page reload" do
      sign_in admin
      team_member = create(:team_member, name: "Carlos", active: true)
      visit team_members_path

      within "#team_member_#{team_member.id}" do
        expect(page).to have_content("Ativo")
        expect(page).to have_button("Desativar")

        click_button "Desativar"
      end

      expect(page).to have_content("Colaborador desativado com sucesso.")

      within "#team_member_#{team_member.id}" do
        expect(page).to have_content("Inativo")
        expect(page).to have_button("Ativar")

        click_button "Ativar"
      end

      expect(page).to have_content("Colaborador ativado com sucesso.")

      within "#team_member_#{team_member.id}" do
        expect(page).to have_content("Ativo")
        expect(page).to have_button("Desativar")
      end
    end
  end
end
