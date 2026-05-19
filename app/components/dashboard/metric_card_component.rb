# frozen_string_literal: true

module Dashboard
  class MetricCardComponent < ViewComponent::Base
    def initialize(title:, value:, icon:, tooltip: nil, type: :default)
      @title = title
      @value = value
      @type = type
      @icon = icon
      @tooltip = tooltip
    end

    def icon_color_classes
      case @type
      when :success then "text-green-600 bg-green-50"
      when :warning then "text-amber-600 bg-amber-50"
      when :danger  then "text-red-600 bg-red-50"
      when :info    then "text-blue-600 bg-blue-50"
      else "text-slate-500 bg-slate-50"
      end
    end
  end
end
