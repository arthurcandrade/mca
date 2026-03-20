# frozen_string_literal: true

require "net/http"
require "json"

class CnpjSearchService
  API_URL = "https://brasilapi.com.br/api/cnpj/v1/"

  def initialize(cnpj)
    @cnpj = cnpj.to_s.gsub(/\D/, "")
  end

  def call
    return { success: false, error: "CNPJ inválido" } unless @cnpj.length == 14

    uri = URI("#{API_URL}#{@cnpj}")

    begin
      response = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true, read_timeout: 60) do |http|
        request = Net::HTTP::Get.new(uri)
        http.request(request)
      end

      if response.is_a?(Net::HTTPSuccess)
        data = JSON.parse(response.body)

        {
          success: true,
          supplier: {
            name: data["razao_social"],
            trade: data["nome_fantasia"].presence || data["razao_social"],
            document_identifier: @cnpj
          },
          address: {
            postal_code: data["cep"],
            street_address: data["logradouro"],
            district: data["bairro"],
            city: data["municipio"],
            state: data["uf"],
            complement: data["complemento"] || data["numero"]
          }
        }
      else
        { success: false, error: "CNPJ não encontrado", status: response.code }
      end
    rescue Net::ReadTimeout, Net::OpenTimeout
      { success: false, error: "Tempo de resposta esgotado. Tente novamente." }
    rescue StandardError => e
      { success: false, error: "Erro ao consultar CNPJ: #{e.message}" }
    end
  end
end
