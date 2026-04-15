# frozen_string_literal: true

require "rails_helper"

RSpec.describe "External Services UI Integration", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:user) { create(:user) }

  before do
    sign_in user
  end

  describe "Header integration" do
    before do
      create(:external_service, name: "Proj Plan", url: "https://plan.example", category: :planning, active: true)
      create(:external_service, name: "Proj Exec", url: "https://exec.example", category: :execution, active: true)
      create(:external_service, name: "Proj Other", url: "https://other.example", category: :other, active: true)
      create(:external_service, name: "Hidden Serv", url: "https://hidden.example", category: :hidden, active: true)
      create(:external_service, name: "Inactive Serv", url: "https://inactive.example", category: :other, active: false)
    end

    it "renders planning and execution links in the header" do
      get root_path
      aggregate_failures do
        expect(response.body).to include("Proj Plan")
        expect(response.body).to include("Proj Exec")
      end
    end

    it "renders other links in the 'Externo' dropdown in alphabetical order" do
      create(:external_service, name: "A Other Dev", url: "https://a.example", category: :other, active: true)

      get root_path
      aggregate_failures do
        expect(response.body).to match(/A Other Dev.*Proj Other/m)
        expect(response.body).to include("Externo")
        expect(response.body).to include("Proj Other")
        expect(response.body).to include("other.example")
      end
    end

    it "does not render hidden services" do
      get root_path
      expect(response.body).not_to include("Hidden Serv")
    end

    it "does not render inactive services" do
      get root_path
      expect(response.body).not_to include("Inactive Serv")
    end
  end

  it "does not render Externo dropdown if no active other services" do
    get root_path
    expect(response.body).not_to include("Externo")
  end
end
