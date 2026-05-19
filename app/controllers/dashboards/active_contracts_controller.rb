# frozen_string_literal: true

module Dashboards
  class ActiveContractsController < ApplicationController
    def index
      @contracts = Contract.in_execution
                           .includes(:supplier, contract_plan: :department)
                           .order(:start_date)
      render layout: false
    end
  end
end
