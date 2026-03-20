# frozen_string_literal: true

module PagyHelper
  def pagy_tailwind_nav(pagy)
    return "" if pagy.pages <= 1

    content_tag(:nav, class: "flex items-center justify-between border-t border-gray-200 px-4 sm:px-0 mt-8",
                      aria: { label: "pagination" }) do
      concat(pagy_previous_div(pagy))
      concat(pagy_series_div(pagy))
      concat(pagy_next_div(pagy))
    end
  end

  private

  def pagy_previous_div(pagy)
    content_tag(:div, class: "-mt-px flex w-0 flex-1") do
      if pagy.previous
        link_to(pagy_url_for(pagy, pagy.previous),
                class: "inline-flex items-center border-t-2 border-transparent pr-1 pt-4 text-sm font-medium " \
                       "text-gray-500 hover:border-gray-300 hover:text-gray-700 transition-colors",
                data: { turbo_action: "advance" }) do
          concat(pagy_nav_prev_icon)
          concat("Anterior")
        end
      end
    end
  end

  def pagy_series_div(pagy)
    content_tag(:div, class: "hidden md:-mt-px md:flex") do
      pagy.send(:series).each do |item|
        concat pagy_item_link(pagy, item)
      end
    end
  end

  def pagy_item_link(pagy, item)
    case item
    when Integer then pagy_page_link(pagy, item)
    when String then pagy_current_page_tag(item)
    when :gap then pagy_gap_tag
    end
  end

  def pagy_page_link(pagy, item)
    link_to(item.to_s, pagy_url_for(pagy, item),
            class: "inline-flex items-center border-t-2 border-transparent px-4 pt-4 text-sm font-medium " \
                   "text-gray-500 hover:border-gray-300 hover:text-gray-700 transition-colors",
            data: { turbo_action: "advance" })
  end

  def pagy_current_page_tag(item)
    content_tag(:a, item,
                class: "inline-flex items-center border-t-2 border-indigo-500 px-4 pt-4 text-sm font-medium " \
                       "text-indigo-600",
                aria: { current: "page" })
  end

  def pagy_gap_tag
    content_tag(:span, "...",
                class: "inline-flex items-center border-t-2 border-transparent px-4 pt-4 text-sm font-medium " \
                       "text-gray-500")
  end

  def pagy_next_div(pagy)
    content_tag(:div, class: "-mt-px flex w-0 flex-1 justify-end") do
      if pagy.next
        link_to(pagy_url_for(pagy, pagy.next),
                class: "inline-flex items-center border-t-2 border-transparent pl-1 pt-4 text-sm font-medium " \
                       "text-gray-500 hover:border-gray-300 hover:text-gray-700 transition-colors",
                data: { turbo_action: "advance" }) do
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
