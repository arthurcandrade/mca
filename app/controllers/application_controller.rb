# frozen_string_literal: true

class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  before_action :authenticate_user!
  before_action :set_current_user
  before_action :load_active_external_services
  around_action :set_db_current_user
  include Pundit::Authorization
  include Pagy::Method

  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized
  rescue_from ActiveRecord::RecordNotFound, with: :not_found
  rescue_from Pagy::RangeError, with: :redirect_to_last_page

  def not_found
    render template: "errors/not_found", status: :not_found, layout: "application"
  end

  private

  def load_active_external_services
    @grouped_external_services = ExternalService.active.order(:name).group_by(&:category)
  end

  def set_current_user
    Current.user = current_user
  end

  def set_db_current_user
    user_id = Current.user&.id || ""
    request_id = request.request_id || ""

    # Using SET instead of SET LOCAL because we are outside a transaction block at the controller level
    ActiveRecord::Base.connection.execute("SET app.current_user_id = '#{user_id}'")
    ActiveRecord::Base.connection.execute("SET app.request_id = '#{request_id}'")
    yield
  ensure
    ActiveRecord::Base.connection.execute("SET app.current_user_id = ''")
    ActiveRecord::Base.connection.execute("SET app.request_id = ''")
  end

  def redirect_with_turbo_flash(path, notice: nil, alert: nil)
    respond_to do |format|
      format.html { redirect_to path, notice: notice, alert: alert }
      format.turbo_stream { render_turbo_flash(notice, alert) }
    end
  end

  def format_save_success(format, path = nil)
    notice = t("#{controller_name}.#{action_name}.success",
               default: t("flash.actions.#{action_name}.success", default: "Operação realizada com sucesso."))
    redirect_path = path || @record_path || default_save_redirect_path

    format.html { redirect_to redirect_path, notice: notice }
    format.turbo_stream
  end

  def default_save_redirect_path
    if @record&.persisted?
      begin
        url_for(action: :show, id: @record.id)
      rescue StandardError
        root_path
      end
    else
      root_path
    end
  end

  def render_turbo_flash(notice, alert)
    render turbo_stream: [
      turbo_stream.update("modal", ""),
      turbo_stream.append("flash-messages",
                          helpers.render(::FlashComponent.new(type: notice ? "notice" : "alert",
                                                              message: notice || alert)))
    ]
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
