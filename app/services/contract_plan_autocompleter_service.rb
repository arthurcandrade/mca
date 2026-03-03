class ContractPlanAutocompleterService
  def initialize(query = nil)
    @query = query
  end

  def call
    ContractPlan.where.missing(:contract)
                .includes(:contracting_area, :contract_type, :financial_resource_type)
                .search(@query)
                .limit(10)
  end
end
