# frozen_string_literal: true

require "rails_helper"
require "ostruct"

RSpec.describe ContractPlans::SimpaticSessionsController, type: :request do
  let(:user) { create(:user) }
  let(:contract_plan) { create(:contract_plan) }

  before do
    sign_in user
    create(:assignment, user: user, role: create(:role, slug: "admin"))
  end

  describe "POST /contract_plans/:contract_plan_id/simpatic_sessions" do
    let(:url) { contract_plan_simpatic_sessions_path(contract_plan) }

    context "when the service succeeds" do
      before do
        allow(Simpatic::CreateSessionService).to receive(:call)
          .with(contract_plan: contract_plan, user: user)
          .and_return(double(success?: true, value: { url: "http://example.com/?token=123" }))
      end

      it "returns 200 OK and URL" do
        post url, as: :json
        expect(response).to have_http_status(:ok)
        expect(response.parsed_body).to eq("url" => "http://example.com/?token=123")
      end
    end

    context "when the service fails" do
      before do
        allow(Simpatic::CreateSessionService).to receive(:call)
          .with(contract_plan: contract_plan, user: user)
          .and_return(double(success?: false, error: "Algo deu errado"))
      end

      it "returns 422 Unprocessable Content and error message" do
        post url, as: :json
        expect(response).to have_http_status(:unprocessable_content)
        expect(response.parsed_body).to eq("error" => "Algo deu errado")
      end
    end

    context "when unauthorized" do
      let(:guest) { create(:user) }

      before do
        sign_in guest
      end

      it "returns 302 Found" do
        post url, as: :json
        expect(response).to have_http_status(:found)
      end
    end
  end
end
