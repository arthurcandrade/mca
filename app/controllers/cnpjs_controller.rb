# frozen_string_literal: true

class CnpjsController < ApplicationController
  def search
    cnpj = params[:q]

    if cnpj.blank?
      render json: { success: false, error: "CNPJ não informado" }, status: :bad_request
      return
    end

    service_result = CnpjSearchService.new(cnpj).call

    if service_result[:success]
      render json: service_result
    else
      render json: service_result, status: :not_found
    end
  end
end
