# frozen_string_literal: true

module ApplicationHelper
  include Pagy::Method

  def pagy_tailwind_nav(pagy)
    return "" if pagy.pages <= 1

    content_tag(:nav, class: "flex items-center justify-between border-t border-gray-200 px-4 sm:px-0 mt-8",
                      aria: { label: "Pagination" }) do
      concat(content_tag(:div, class: "-mt-px flex w-0 flex-1") do
        if pagy.previous
          link_to(pagy_url_for(pagy, pagy.previous),
                  class: "inline-flex items-center border-t-2 border-transparent pr-1 pt-4 text-sm font-medium text-gray-500 hover:border-gray-300 hover:text-gray-700 transition-colors", data: { turbo_action: "advance" }) do
            concat(content_tag(:svg, class: "mr-3 h-5 w-5 text-gray-400", viewBox: "0 0 20 20", fill: "currentColor",
                                     "aria-hidden": "true") do
              content_tag(:path, nil, fill_rule: "evenodd",
                                      d: "M18 10a.75.75 0 01-.75.75H4.66l2.1 1.95a.75.75 0 11-1.02 1.1l-3.5-3.25a.75.75 0 010-1.1l3.5-3.25a.75.75 0 111.02 1.1l-2.1 1.95h12.59A.75.75 0 0118 10z", clip_rule: "evenodd")
            end)
            concat("Anterior")
          end
        end
      end)

      concat(content_tag(:div, class: "hidden md:-mt-px md:flex") do
        pagy.send(:series).each do |item|
          case item
          when Integer
            concat link_to(item.to_s, pagy_url_for(pagy, item),
                           class: "inline-flex items-center border-t-2 border-transparent px-4 pt-4 text-sm font-medium text-gray-500 hover:border-gray-300 hover:text-gray-700 transition-colors", data: { turbo_action: "advance" })
          when String
            concat content_tag(:a, item,
                               class: "inline-flex items-center border-t-2 border-indigo-500 px-4 pt-4 text-sm font-medium text-indigo-600", aria: { current: "page" })
          when :gap
            concat content_tag(:span, "...",
                               class: "inline-flex items-center border-t-2 border-transparent px-4 pt-4 text-sm font-medium text-gray-500")
          end
        end
      end)

      concat(content_tag(:div, class: "-mt-px flex w-0 flex-1 justify-end") do
        if pagy.next
          link_to(pagy_url_for(pagy, pagy.next),
                  class: "inline-flex items-center border-t-2 border-transparent pl-1 pt-4 text-sm font-medium text-gray-500 hover:border-gray-300 hover:text-gray-700 transition-colors", data: { turbo_action: "advance" }) do
            concat("Próximo")
            concat(content_tag(:svg, class: "ml-3 h-5 w-5 text-gray-400", viewBox: "0 0 20 20", fill: "currentColor",
                                     "aria-hidden": "true") do
              content_tag(:path, nil, fill_rule: "evenodd",
                                      d: "M2 10a.75.75 0 01.75-.75h12.59l-2.1-1.95a.75.75 0 111.02-1.1l3.5 3.25a.75.75 0 010 1.1l-3.5 3.25a.75.75 0 11-1.02-1.1l2.1-1.95H2.75A.75.75 0 012 10z", clip_rule: "evenodd")
            end)
          end
        end
      end)
    end
  end

  def pagy_url_for(_pagy, page)
    url_for(params.to_unsafe_h.merge(page: page))
  end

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
      concat content_tag(:div, "R$",
                         class: "pointer-events-none absolute inset-y-0 left-0 flex items-center pl-3 text-gray-700 sm:text-sm")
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
                            data: { action: "input->currency#input", currency_target: "input" })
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
