class ParametersController < ApplicationController
  def index
    @payment_types = PaymentType.order(:name)
    @contracting_areas = ContractingArea.order(:name)
    @contract_types = ContractType.order(:name)
    @contract_management_roles = ContractManagementRole.order(:name)
    @job_titles = JobTitle.order(:name)
  end
end
