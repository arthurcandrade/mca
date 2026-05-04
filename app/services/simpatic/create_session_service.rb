# frozen_string_literal: true

require "jwt"
require "net/http"
require "uri"
require "json"

module Simpatic
  Result = Struct.new(:success?, :value, :error, keyword_init: true)

  class CreateSessionService
    def self.call(...)
      new(...).call
    end

    def initialize(contract_plan:, user:)
      self.contract_plan = contract_plan
      self.user = user
    end

    def call
      if simpatic_service&.url.blank?
        return Result.new(success?: false,
                          error: "O serviço SIMPATIC não está configurado no sistema.")
      end

      response = request_session
      parse_response(response)
    rescue StandardError => e
      Result.new(success?: false, error: "Erro na comunicação com SIMPATIC: #{e.message}")
    end

    private

    attr_accessor :contract_plan, :user

    def parse_response(response)
      if response.is_a?(Net::HTTPSuccess)
        handle_success(response)
      else
        Result.new(success?: false, error: "Erro na comunicação com SIMPATIC (#{response.code}).")
      end
    end

    def handle_success(response)
      token = JSON.parse(response.body)["token"]
      if token.present?
        Result.new(success?: true, value: { url: "#{simpatic_page.url.chomp('/')}/arca/session/#{token}" })
      else
        Result.new(success?: false, error: "Token inválido retornado pelo SIMPATIC.")
      end
    end

    def simpatic_service
      return @simpatic_service if defined?(@simpatic_service)

      @simpatic_service = ExternalService.find_by(slug: :simpatic_service)
    end

    def simpatic_page
      return @simpatic_page if defined?(@simpatic_page)

      @simpatic_page = ExternalService.find_by(slug: :simpatic)
    end

    def request_session
      uri = URI("#{simpatic_service.url}/arca/session")
      http = build_http(uri)
      request = build_request(uri)
      http.request(request)
    end

    def build_http(uri)
      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = uri.scheme == "https"
      http.open_timeout = 5
      http.read_timeout = 10
      http
    end

    def build_request(uri)
      request = Net::HTTP::Post.new(uri.path.presence || "/")
      request["Content-Type"] = "application/json"
      request["Authorization"] = "Bearer #{jwt_token}"
      request.body = payload.to_json
      request
    end

    def jwt_token
      secret_key = Rails.application.credentials.simpatic&.dig(:secret_key)
      raise "Secret key do SIMPATIC não configurada nas credenciais" if secret_key.blank?

      data = { user_id: user.id, exp: 1.minute.from_now.to_i }
      ::JWT.encode(data, secret_key, "HS256")
    end

    def payload
      base_payload.merge(contract_payload)
    end

    def base_payload
      {
        id: contract_plan.id,
        user_name: user.name,
        user_id: user.id
      }
    end

    def contract_payload
      {
        pca: pca_code,
        demanda_unidade: contract_plan.object_name,
        grau_prioridade: priority_level_i18n,
        justificativa: contract_plan.justification,
        valor_estimado: formatted_estimated_value,
        modelo: contract_model_i18n,
        data_prevista: formatted_estimated_date,
        investimento_custeio: financial_resource_type_i18n
      }
    end

    def financial_resource_type_i18n
      return nil unless contract_plan.financial_resource_type

      I18n.t("activerecord.attributes.contract_plan.financial_resource_types.#{contract_plan.financial_resource_type}")
    end

    def formatted_estimated_value
      ActionController::Base.helpers.humanized_money_with_symbol(contract_plan.estimated_value)
    end

    def formatted_estimated_date
      contract_plan.estimated_date&.strftime("%d/%m/%Y")
    end

    def pca_code
      contract_plan.pca_code.present? ? "PCA #{contract_plan.pca_code}/#{contract_plan.pca_year}" : nil
    end

    def priority_level_i18n
      return nil unless contract_plan.priority_level

      I18n.t("activerecord.attributes.contract_plan.priority_levels.#{contract_plan.priority_level}")
    end

    def contract_model_i18n
      return nil unless contract_plan.contract_model

      I18n.t("activerecord.attributes.contract_plan.contract_models.#{contract_plan.contract_model}")
    end
  end
end
