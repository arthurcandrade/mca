# frozen_string_literal: true

module CurrencyHelper
  def currency_field(form, attribute, options = {})
    content_tag(:div, class: "relative mt-1 rounded-md shadow-sm", data: { controller: "currency" }) do
      concat currency_symbol_prefix
      val = form.object.public_send(attribute)
      concat form.hidden_field(attribute, value: format_currency_for_input(val), data: { currency_target: "hidden" })
      concat currency_text_input(val, options)
    end
  end

  def format_currency_for_input(val)
    case val
    when Money then number_with_precision(val.to_d, precision: 2, separator: ",", delimiter: "")
    when Numeric then number_with_precision(val, precision: 2, separator: ",", delimiter: "")
    else ""
    end
  end

  private

  def currency_symbol_prefix
    content_tag(:div, "R$",
                class: "pointer-events-none absolute inset-y-0 left-0 flex " \
                       "items-center pl-3 text-gray-700 sm:text-sm")
  end

  def currency_text_input(val, options)
    formatted_value = nil
    if val.is_a?(Money) || val.is_a?(Numeric)
      formatted_value = number_with_precision(val.to_d, precision: 2, separator: ",", delimiter: ".")
    end

    text_field_tag(nil, formatted_value,
                   class: "block w-full rounded-md border-gray-300 pl-10 focus:border-indigo-500 " \
                          "focus:ring-indigo-500 sm:text-sm #{options[:class]}",
                   placeholder: "0,00",
                   data: { action: "input->currency#input", currency_target: "input" })
  end
end
