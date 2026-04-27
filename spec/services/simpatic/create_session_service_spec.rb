# frozen_string_literal: true

require "rails_helper"
require "ostruct"

RSpec.describe Simpatic::CreateSessionService do
  subject(:service) { described_class.new(contract_plan: contract_plan, user: user) }

  let(:contract_plan) { create(:contract_plan, estimated_value: 1500.0, object_name: "Test Name") }
  let(:user) { create(:user) }
  let(:simpatic_url) { "https://simpatic.example.com/api/sessions" }
  let(:secret_key) { "test_secret_key" }

  before do
    allow(Rails.application.credentials).to receive(:simpatic).and_return(secret_key: secret_key)
  end

  context "when SIMPATIC service is not configured" do
    it "returns a failure" do
      result = service.call
      expect(result.success?).to be false
      expect(result.error).to eq("O serviço SIMPATIC não está configurado no sistema.")
    end
  end

  context "when SIMPATIC service is configured" do
    before do
      create(:external_service, slug: :simpatic, url: simpatic_url)
    end

    context "with a successful request" do
      let(:response_body) { { token: "abc123token" }.to_json }

      before do
        stub_request(:post, simpatic_url)
          .to_return(status: 200, body: response_body, headers: { "Content-Type" => "application/json" })
      end

      it "returns a success with the URL", :aggregate_failures do
        result = service.call
        expect(result.success?).to be true
        expect(result.value[:url]).to eq("https://simpatic.example.com/api/sessions/?token=abc123token")
      end

      it "sends the correct payload", :aggregate_failures do
        service.call

        expect(WebMock).to(have_requested(:post, simpatic_url).with do |req|
          payload = JSON.parse(req.body)
          expect(payload["id"]).to eq(contract_plan.id)
          expect(payload["user_id"]).to eq(user.id)
          expect(payload["valor_estimado"]).to include("1.500")
          expect(payload["demanda_unidade"]).to eq("Test Name")
          expect(req.headers["Authorization"]).to match(/Bearer /)
          expect(req.headers["Content-Type"]).to eq("application/json")
        end)
      end
    end

    context "with a failed request" do
      before do
        stub_request(:post, simpatic_url)
          .to_return(status: 422, body: { error: "Invalid data" }.to_json)
      end

      it "returns a failure" do
        result = service.call
        expect(result.success?).to be false
        expect(result.error).to include("Erro na comunicação com SIMPATIC (422)")
      end
    end
  end
end
