class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  rescue_from ActiveRecord::RecordNotFound, with: :not_found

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
          turbo_stream.append("flash-messages", partial: "shared/flash_message", locals: { type: notice ? "notice" : "alert", message: notice || alert })
        ]
      end
    end
  end
end
