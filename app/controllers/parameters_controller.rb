class ParametersController < ApplicationController
  def index
    @contracting_areas = ContractingArea.order(:name)
    @contract_types = ContractType.order(:name)
    @contract_management_roles = ContractManagementRole.order(:name)
    @job_titles = JobTitle.order(:name)
    @contract_statuses = ContractStatus.order(:name)
    @contract_models = ContractModel.order(:name)
    @plan_steps = PlanStep.order(:name)
    @financial_resource_types = FinancialResourceType.order(:name)
  end
end
