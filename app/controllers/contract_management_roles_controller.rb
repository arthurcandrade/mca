class ContractManagementRolesController < ApplicationController
  before_action { authorize :parameter, policy_class: ParameterPolicy }
  before_action :set_contract_management_role, only: %i[ update reactivate deactivate ]

  def create
    @contract_management_role = ContractManagementRole.new(contract_management_role_params)

    respond_to do |format|
      if @contract_management_role.save
        format.turbo_stream
      else
        format.turbo_stream { render status: :unprocessable_entity }
      end
    end
  end

  def update
    respond_to do |format|
      if @contract_management_role.update(contract_management_role_params)
        format.turbo_stream
      else
        format.turbo_stream { render status: :unprocessable_entity }
      end
    end
  end

  def reactivate
    if @contract_management_role.update(active: true)
      respond_to do |format|
        format.turbo_stream
      end
    end
  end

  def deactivate
    if @contract_management_role.update(active: false)
      respond_to do |format|
        format.turbo_stream
      end
    end
  end

  private
    def set_contract_management_role
      @contract_management_role = ContractManagementRole.find(params[:id])
    end

    def contract_management_role_params
      params.require(:contract_management_role).permit(:name, :active)
    end
end
