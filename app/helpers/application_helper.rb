module ApplicationHelper
  include Pagy::Frontend

  def sort_link(column, title, frame: "search_results")
    direction = column == params[:sort] && params[:direction] == "asc" ? "desc" : "asc"
    icon = if column == params[:sort]
             direction == "asc" ? "↓" : "↑"
    else
             ""
    end

    link_to "#{title} #{icon}".html_safe,
            request.params.merge(sort: column, direction: direction),
            data: { turbo_frame: frame, turbo_action: "advance" },
            class: "hover:text-blue-600 transition-colors flex items-center gap-1"
  end
  def flash_turbo_stream(type, message)
    turbo_stream.append "flash-messages", render(::FlashComponent.new(type: type, message: message))
  end

  def currency_field(form, attribute, options = {})
    content_tag(:div, class: "relative mt-1 rounded-md shadow-sm", data: { controller: "currency" }) do
      concat content_tag(:div, "R$", class: "pointer-events-none absolute inset-y-0 left-0 flex items-center pl-3 text-gray-700 sm:text-sm")
      val = form.object.public_send(attribute)
      hidden_value = case val
      when Money then number_with_precision(val.to_d, precision: 2, separator: ",", delimiter: "")
      when Numeric then number_with_precision(val, precision: 2, separator: ",", delimiter: "")
      else ""
      end

      concat form.hidden_field(attribute, value: hidden_value, data: { currency_target: "hidden" })

      formatted_value = nil
      if val.is_a?(Money) || val.is_a?(Numeric)
        formatted_value = number_with_precision(val.to_d, precision: 2, separator: ",", delimiter: ".")
      end

      concat text_field_tag(nil, formatted_value,
        class: "block w-full rounded-md border-gray-300 pl-10 focus:border-indigo-500 focus:ring-indigo-500 sm:text-sm #{options[:class]}",
        placeholder: "0,00",
        data: { action: "input->currency#input", currency_target: "input" }
      )
    end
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
