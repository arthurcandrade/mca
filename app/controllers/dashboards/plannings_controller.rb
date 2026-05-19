# frozen_string_literal: true

module Dashboards
  class PlanningsController < ApplicationController
    def index
      @plannings = ContractPlan.where.not(status: %i[gestao arquivo])
                               .includes(:department)
                               .order(estimated_date: :desc)
      render layout: false
    end
  end
end
