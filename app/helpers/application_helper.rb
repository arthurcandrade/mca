module ApplicationHelper
  def flash_turbo_stream(type, message)
    turbo_stream.append "flash-messages", partial: "shared/flash_message", locals: { type: type, message: message }
  end

  def currency_field(form, attribute, options = {})
    content_tag(:div, class: "relative mt-1 rounded-md shadow-sm", data: { controller: "currency" }) do
      concat content_tag(:div, "R$", class: "pointer-events-none absolute inset-y-0 left-0 flex items-center pl-3 text-gray-500 sm:text-sm")
      concat form.hidden_field(attribute, data: { currency_target: "hidden" })

      formatted_value = if form.object.public_send(attribute).present?
                          number_with_precision(form.object.public_send(attribute), precision: 2, separator: ",", delimiter: ".")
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
