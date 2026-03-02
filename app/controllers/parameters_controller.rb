class ParametersController < ApplicationController
  def index
    @contracting_areas = ContractingArea.order(:name)
    @contract_types = ContractType.order(:name)
    @contract_management_roles = ContractManagementRole.order(:name)
    @job_titles = JobTitle.order(:name)
    @financial_resource_types = FinancialResourceType.order(:name)
  end
end
