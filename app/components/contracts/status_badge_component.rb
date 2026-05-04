# frozen_string_literal: true

module Contracts
  class StatusBadgeComponent < ViewComponent::Base
    delegate :status, to: :@contract

    def initialize(contract:, variant: :badge)
      @contract = contract
      @variant = variant
    end

    def label
      I18n.t("enums.contract.status.#{status}")
    end

    def classes
      @variant == :pill ? pill_classes : badge_classes
    end

    private

    def pill_classes
      base = "inline-flex items-center px-3 py-1 rounded-full text-xs font-semibold border"
      case status
      when :expiring then "#{base} bg-yellow-100 text-yellow-800 border-yellow-200"
      when :active then "#{base} bg-green-100 text-green-800 border-green-200"
      else "#{base} bg-red-100 text-red-800 border-red-200"
      end
    end

    def badge_classes
      base = "inline-flex items-center px-2 py-1 rounded-md text-xs font-medium ring-1 ring-inset"
      case status
      when :expiring then "#{base} bg-yellow-50 text-yellow-700 ring-yellow-600/20"
      when :active then "#{base} bg-green-50 text-green-700 ring-green-600/20"
      else "#{base} bg-red-50 text-red-700 ring-red-600/10"
      end
    end
  end
end
