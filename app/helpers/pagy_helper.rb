# frozen_string_literal: true

module PagyHelper
  def pagy_tailwind_nav(pagy)
    return "" if pagy.pages <= 1

    content_tag(:nav, class: "flex justify-center sm:justify-end", aria: { label: "pagination" }) do
      content_tag(:ul, class: "inline-flex items-center -space-x-px shadow-sm rounded-md") do
        concat(pagy_previous_div(pagy))
        pagy.send(:series).each { |item| concat pagy_item_link(pagy, item) }
        concat(pagy_next_div(pagy))
      end
    end
  end

  private

  def pagy_previous_div(pagy)
    if pagy.previous
      content_tag(:li) do
        link_to(pagy_url_for(pagy, pagy.previous),
                class: "relative inline-flex items-center px-3 py-2 text-sm font-medium text-gray-500 bg-white border border-gray-300 rounded-l-md hover:bg-gray-50 focus:z-10 focus:ring-1 focus:ring-blue-500 focus:border-blue-500 transition-colors",
                data: { turbo_action: "advance" }) do
          concat(pagy_nav_prev_icon)
          concat("Anterior")
        end
      end
    else
      content_tag(:li) do
        content_tag(:span,
                    class: "relative inline-flex items-center px-3 py-2 text-sm font-medium text-gray-300 bg-gray-50 border border-gray-300 rounded-l-md cursor-not-allowed") do
          concat(pagy_nav_prev_icon)
          concat("Anterior")
        end
      end
    end
  end

  def pagy_series_div(pagy)
    # Not used anymore
  end

  def pagy_item_link(pagy, item)
    case item
    when Integer then pagy_page_link(pagy, item)
    when String then pagy_current_page_tag(item)
    when :gap then pagy_gap_tag
    end
  end

  def pagy_page_link(pagy, item)
    content_tag(:li) do
      link_to(item.to_s, pagy_url_for(pagy, item),
              class: "relative hidden sm:inline-flex items-center px-4 py-2 text-sm font-medium text-gray-700 bg-white border border-gray-300 hover:bg-gray-50 focus:z-10 focus:ring-1 focus:ring-blue-500 focus:border-blue-500 transition-colors",
              data: { turbo_action: "advance" })
    end
  end

  def pagy_current_page_tag(item)
    content_tag(:li) do
      content_tag(:span, item,
                  class: "relative inline-flex items-center px-4 py-2 text-sm font-semibold text-blue-600 bg-blue-50 border border-blue-500 z-10",
                  aria: { current: "page" })
    end
  end

  def pagy_gap_tag
    content_tag(:li) do
      content_tag(:span, "...",
                  class: "relative hidden sm:inline-flex items-center px-4 py-2 text-sm font-medium text-gray-700 bg-white border border-gray-300 cursor-default")
    end
  end

  def pagy_next_div(pagy)
    if pagy.next
      content_tag(:li) do
        link_to(pagy_url_for(pagy, pagy.next),
                class: "relative inline-flex items-center px-3 py-2 text-sm font-medium text-gray-500 bg-white border border-gray-300 rounded-r-md hover:bg-gray-50 focus:z-10 focus:ring-1 focus:ring-blue-500 focus:border-blue-500 transition-colors",
                data: { turbo_action: "advance" }) do
          concat("Próximo")
          concat(pagy_nav_next_icon)
        end
      end
    else
      content_tag(:li) do
        content_tag(:span,
                    class: "relative inline-flex items-center px-3 py-2 text-sm font-medium text-gray-300 bg-gray-50 border border-gray-300 rounded-r-md cursor-not-allowed") do
          concat("Próximo")
          concat(pagy_nav_next_icon)
        end
      end
    end
  end

  def pagy_nav_prev_icon
    content_tag(:svg, class: "mr-3 h-5 w-5 text-gray-400", viewBox: "0 0 20 20", fill: "currentColor",
                      aria: { hidden: "true" }) do
      content_tag(:path, nil, fill_rule: "evenodd", clip_rule: "evenodd",
                              d: "M18 10a.75.75 0 01-.75.75H4.66l2.1 1.95a.75.75 0 11-1.02 1.1l-3.5-3.25" \
                                 "a.75.75 0 010-1.1l3.5-3.25a.75.75 0 111.02 1.1l-2.1 1.95h12.59A.75.75 0 0118 10z")
    end
  end

  def pagy_nav_next_icon
    content_tag(:svg, class: "ml-3 h-5 w-5 text-gray-400", viewBox: "0 0 20 20", fill: "currentColor",
                      aria: { hidden: "true" }) do
      content_tag(:path, nil, fill_rule: "evenodd", clip_rule: "evenodd",
                              d: "M2 10a.75.75 0 01.75-.75h12.59l-2.1-1.95a.75.75 0 111.02-1.1l3.5 3.25" \
                                 "a.75.75 0 010 1.1l-3.5 3.25a.75.75 0 11-1.02-1.1l2.1-1.95H2.75A.75.75 0 012 10z")
    end
  end

  def pagy_url_for(_pagy, page)
    url_for(params.to_unsafe_h.merge(page: page))
  end
end
