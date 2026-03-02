class ContractStatusesController < ApplicationController
  before_action :set_contract_status, only: [ :update ]

  def create
    @contract_status = ContractStatus.new(contract_status_params)
    if @contract_status.save
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to parameters_path, notice: "Status de Planejamento criado com sucesso." }
      end
    else
      render turbo_stream: turbo_stream.replace("contract_status_form", partial: "parameters/form", locals: { record: @contract_status, custom_id: "contract_status" })
    end
  end

  def update
    if @contract_status.update(contract_status_params)
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to parameters_path, notice: "Status de Planejamento atualizado com sucesso." }
      end
    else
      render turbo_stream: turbo_stream.replace("contract_status_form_#{@contract_status.id}", partial: "parameters/form", locals: { record: @contract_status, custom_id: "contract_status_#{@contract_status.id}" })
    end
  end

  private

  def set_contract_status
    @contract_status = ContractStatus.find(params[:id])
  end

  def contract_status_params
    params.require(:contract_status).permit(:name, :active)
  end
end
