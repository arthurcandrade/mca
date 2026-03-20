# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Cnpjs", type: :request do
  describe "GET /search_cnpj" do
    let(:service_mock) { instance_double(CnpjSearchService) }

    before do
      allow(CnpjSearchService).to receive(:new).and_return(service_mock)
    end

    context "when cnpj parameter is missing or blank" do
      it "returns 400 bad request" do
        get search_cnpj_path, params: { q: "" }
        expect(response).to have_http_status(:bad_request)
        json = response.parsed_body
        expect(json["success"]).to be_falsey
        expect(json["error"]).to eq("CNPJ não informado")
      end
    end

    context "when service returns success" do
      let(:mock_result) do
        {
          success: true,
          supplier: { name: "TEST", trade: "TEST" },
          address: { postal_code: "12345678" }
        }
      end

      before do
        allow(service_mock).to receive(:call).and_return(mock_result)
      end

      it "returns 200 and the JSON payload" do
        get search_cnpj_path, params: { q: "19131243000197" }
        expect(response).to have_http_status(:success)
        expect(response.parsed_body["success"]).to be_truthy
      end
    end

    context "when service returns failure" do
      let(:mock_result) { { success: false, error: "Not found" } }

      before do
        allow(service_mock).to receive(:call).and_return(mock_result)
      end

      it "returns 404 not found" do
        get search_cnpj_path, params: { q: "00000000000000" }
        expect(response).to have_http_status(:not_found)
        expect(response.parsed_body["success"]).to be_falsey
      end
    end
  end
end
