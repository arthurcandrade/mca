# frozen_string_literal: true

module Dashboards
  class NewContractsController < ApplicationController
    def index
      @contracts = Contract.where(start_date: 30.days.ago..)
                           .includes(:supplier, contract_plan: :department)
                           .order(start_date: :desc)
      render layout: false
    end
  end
end
