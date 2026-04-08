# frozen_string_literal: true

class CnpjsController < ApplicationController
  def search
    cnpj = params[:q]

    if cnpj.blank?
      render json: { success: false, error: "CNPJ não informado" }, status: :bad_request
    else
      render_cnpj_result(CnpjSearchService.new(cnpj).call)
    end
  end

  private

  def render_cnpj_result(result)
    status = result[:success] ? :ok : :not_found
    render json: result, status: status
  end
end
