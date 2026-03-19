# frozen_string_literal: true

class FlashComponent < ViewComponent::Base
  def initialize(type:, message:)
    @type = type.to_s
    @message = message
  end

  def container_classes
    base = "bg-white border-l-4 px-4 py-3 rounded-lg shadow-lg max-w-sm transition-all duration-300 transform translate-y-0 opacity-100"
    type_color = @type == "notice" ? "border-green-500" : "border-red-500"
    "#{base} #{type_color}"
  end

  def message_classes
    @type == "notice" ? "text-green-700" : "text-red-700"
  end
end
