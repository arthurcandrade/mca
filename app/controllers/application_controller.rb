# frozen_string_literal: true

class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  before_action :authenticate_user!
  include Pundit::Authorization
  include Pagy::Method

  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized
  rescue_from ActiveRecord::RecordNotFound, with: :not_found
  rescue_from Pagy::RangeError, with: :redirect_to_last_page

  def not_found
    render template: "errors/not_found", status: :not_found, layout: "application"
  end

  private

  def redirect_with_turbo_flash(path, notice: nil, alert: nil)
    respond_to do |format|
      format.html { redirect_to path, notice: notice, alert: alert }
      format.turbo_stream do
        render turbo_stream: [
          turbo_stream.update("modal", ""),
          turbo_stream.append("flash-messages",
                              helpers.render(::FlashComponent.new(type: notice ? "notice" : "alert",
                                                                  message: notice || alert)))
        ]
      end
    end
  end

  def user_not_authorized
    flash[:alert] = I18n.t("pundit.not_authorized", default: "Você não tem permissão para realizar esta ação.")
    redirect_back_or_to(root_path)
  end

  def redirect_to_last_page(exception)
    redirect_to url_for(params.to_unsafe_h.merge(page: exception.pagy.last)),
                alert: I18n.t("pagy.exceptions.overflow",
                              default: "Página não encontrada. Redirecionado para a última página disponível.")
  end
end
