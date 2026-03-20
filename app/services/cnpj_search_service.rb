# frozen_string_literal: true

require "net/http"
require "json"

class CnpjSearchService
  API_URL = "https://brasilapi.com.br/api/cnpj/v1/"

  def initialize(cnpj)
    @cnpj = cnpj.to_s.gsub(/\D/, "")
  end

  def call
    return { success: false, error: I18n.t("errors.messages.invalid_cnpj") } unless valid_cnpj?

    perform_search
  rescue Net::ReadTimeout, Net::OpenTimeout
    { success: false, error: I18n.t("errors.messages.timeout") }
  rescue StandardError => e
    { success: false, error: "#{I18n.t('errors.messages.search_error')}: #{e.message}" }
  end

  private

  def valid_cnpj?
    @cnpj.length == 14
  end

  def perform_search
    uri = URI("#{API_URL}#{@cnpj}")
    response = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true, read_timeout: 60) do |http|
      http.request(Net::HTTP::Get.new(uri))
    end

    if response.is_a?(Net::HTTPSuccess)
      { success: true }.merge(parse_response(response.body))
    else
      { success: false, error: I18n.t("errors.messages.not_found"), status: response.code }
    end
  end

  def parse_response(body)
    data = JSON.parse(body)
    {
      supplier: map_supplier_data(data),
      address: map_address_data(data)
    }
  end

  def map_supplier_data(data)
    {
      name: data["razao_social"],
      trade: data["nome_fantasia"].presence || data["razao_social"],
      document_identifier: @cnpj
    }
  end

  def map_address_data(data)
    {
      postal_code: data["cep"],
      street_address: data["logradouro"],
      district: data["bairro"],
      city: data["municipio"],
      state: data["uf"],
      complement: data["complemento"] || data["numero"]
    }
  end
end
