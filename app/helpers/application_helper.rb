module ApplicationHelper
  def flash_turbo_stream(type, message)
    turbo_stream.append "flash-messages", partial: "shared/flash_message", locals: { type: type, message: message }
  end
end
