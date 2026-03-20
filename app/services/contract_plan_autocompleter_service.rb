# frozen_string_literal: true

class ContractPlanAutocompleterService
  def initialize(query = nil)
    @query = query
  end

  def call
    ContractPlan.where.missing(:contracts)
                .includes(:department, :contract_type, :financial_resource_type)
                .search(@query)
                .limit(10)
  end
end
