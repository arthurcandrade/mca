class ParametersController < ApplicationController
  def index
    @contracting_areas = ContractingArea.where(active: true).order(:name)
    @inactive_contracting_areas = ContractingArea.where(active: false).order(:name)

    @contract_types = ContractType.where(active: true).order(:name)
    @inactive_contract_types = ContractType.where(active: false).order(:name)

    @contract_management_roles = ContractManagementRole.where(active: true).order(:name)
    @inactive_contract_management_roles = ContractManagementRole.where(active: false).order(:name)

    @job_titles = JobTitle.where(active: true).order(:name)
    @inactive_job_titles = JobTitle.where(active: false).order(:name)

    @financial_resource_types = FinancialResourceType.where(active: true).order(:name)
    @inactive_financial_resource_types = FinancialResourceType.where(active: false).order(:name)
  end
end
