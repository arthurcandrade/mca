# frozen_string_literal: true

module Dashboards
  class ExpiringContractsController < ApplicationController
    def index
      @contracts = Contract.expiring.includes(:supplier, contract_plan: :department).order(:end_date)
      render layout: false
    end
  end
end
