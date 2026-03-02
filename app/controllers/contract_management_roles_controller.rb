class ContractManagementRolesController < ApplicationController
  before_action :set_contract_management_role, only: %i[ update reactivate ]

  def create
    @contract_management_role = ContractManagementRole.new(contract_management_role_params)

    if @contract_management_role.save
      respond_to do |format|
        format.turbo_stream
      end
    end
  end

  def update
    if @contract_management_role.update(contract_management_role_params)
      respond_to do |format|
        format.turbo_stream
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

  private
    def set_contract_management_role
      @contract_management_role = ContractManagementRole.find(params[:id])
    end

    def contract_management_role_params
      params.require(:contract_management_role).permit(:name, :active)
    end
end
