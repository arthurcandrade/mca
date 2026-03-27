# frozen_string_literal: true

module ApplicationHelper
  include Pagy::Method
  include PagyHelper
  include CurrencyHelper

  def sort_link(column, title, frame: "search_results")
    direction = column == params[:sort] && params[:direction] == "asc" ? "desc" : "asc"
    icon = if column == params[:sort]
             direction == "asc" ? "↓" : "↑"
           else
             "↑↓"
           end

    link_to safe_join([ title, icon ], " "),
            request.params.merge(sort: column, direction: direction),
            data: { turbo_frame: frame, turbo_action: "advance" },
            class: "hover:text-blue-600 transition-colors flex items-center gap-1"
  end

  def flash_turbo_stream(type, message)
    turbo_stream.append "flash-messages", render(::FlashComponent.new(type: type, message: message))
  end

  def format_phone(phone)
    return phone if phone.blank?

    digits = phone.gsub(/\D/, "")
    case digits.length
    when 11 then digits.gsub(/^(\d{2})(\d{5})(\d{4})$/, '(\1) \2-\3')
    when 10 then digits.gsub(/^(\d{2})(\d{4})(\d{4})$/, '(\1) \2-\3')
    else phone
    end
  end
end
