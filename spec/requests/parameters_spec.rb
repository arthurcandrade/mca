# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Parameters", type: :request do
  let(:user) { create(:user) }

  before do
    user.roles << create(:role, slug: "manager")
    sign_in user
  end

  describe "GET /parameters" do
    it "renders the index with all parameter types" do
      get parameters_path
      expect(response).to be_successful
      expect(response.body).to include("Departamentos")
      expect(response.body).to include("Tipos de Contratação")
    end
  end

  describe "Specific parameter (e.g., Departments)" do
    it "renders the specific parameter index" do
      get departments_path
      expect(response).to be_successful
    end
  end
end
