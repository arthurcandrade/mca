# frozen_string_literal: true

require "rails_helper"

RSpec.describe CnpjSearchService, type: :service do
  let(:valid_cnpj) { "19131243000197" }
  let(:invalid_cnpj) { "123" }

  describe "#call" do
    context "when cnpj length is invalid" do
      it "returns a failure early without calling API" do
        result = described_class.new(invalid_cnpj).call
        expect(result[:success]).to be_falsey
        expect(result[:error]).to eq("CNPJ inválido")
      end
    end

    context "when API returns successfully" do
      let(:api_response) do
        {
          "razao_social" => "EMPRESA DE TESTE LTDA",
          "nome_fantasia" => "TESTE CORP",
          "cep" => "70000000",
          "logradouro" => "EQN 123",
          "numero" => "42",
          "complemento" => "SALA 1",
          "bairro" => "Asa Norte",
          "municipio" => "Brasília",
          "uf" => "DF"
        }.to_json
      end

      before do
        stub_request(:get, "https://brasilapi.com.br/api/cnpj/v1/#{valid_cnpj}")
          .to_return(status: 200, body: api_response, headers: { "Content-Type" => "application/json" })
      end

      it "returns success and mapped fields" do
        result = described_class.new(valid_cnpj).call
        expect(result[:success]).to be_truthy
        expect(result[:supplier][:name]).to eq("EMPRESA DE TESTE LTDA")
        expect(result[:supplier][:trade]).to eq("TESTE CORP")
        expect(result[:address][:postal_code]).to eq("70000000")
        expect(result[:address][:district]).to eq("Asa Norte")
      end
    end

    context "when API returns not found (e.g. 404)" do
      before do
        stub_request(:get, "https://brasilapi.com.br/api/cnpj/v1/#{valid_cnpj}")
          .to_return(status: 404, body: { message: "CNPJ 19131243000197 não encontrado." }.to_json)
      end

      it "returns failure and error message" do
        result = described_class.new(valid_cnpj).call
        expect(result[:success]).to be_falsey
        expect(result[:error]).to include("não encontrado")
      end
    end

    context "when API times out" do
      before do
        stub_request(:get, "https://brasilapi.com.br/api/cnpj/v1/#{valid_cnpj}")
          .to_raise(Net::ReadTimeout)
      end

      it "handles timeout gracefully" do
        result = described_class.new(valid_cnpj).call
        expect(result[:success]).to be_falsey
        expect(result[:error]).to eq("Tempo de resposta esgotado. Tente novamente.")
      end
    end
  end
end
