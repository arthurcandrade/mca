class ContractPlanAutocompleterService
  def initialize(query = nil)
    @query = query
  end

  def call
    ContractPlan.where.missing(:contract)
                .includes(:department, :contract_type, :financial_resource_type)
                .search(@query)
                .limit(10)
  end
end
