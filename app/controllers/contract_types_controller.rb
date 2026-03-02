class ContractTypesController < ApplicationController
  before_action :set_contract_type, only: [ :update, :reactivate ]

  def create
    @contract_type = ContractType.new(contract_type_params)
    if @contract_type.save
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to parameters_path, notice: "Tipo de Contratação criado com sucesso." }
      end
    else
      render turbo_stream: turbo_stream.replace("contract_type_form", partial: "parameters/form", locals: { record: @contract_type, custom_id: "contract_type" })
    end
  end

  def update
    if @contract_type.update(contract_type_params)
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to parameters_path, notice: "Tipo de Contratação atualizado com sucesso." }
      end
    else
      render turbo_stream: turbo_stream.replace("contract_type_form_#{@contract_type.id}", partial: "parameters/form", locals: { record: @contract_type, custom_id: "contract_type_#{@contract_type.id}" })
    end
  end

  def reactivate
    if @contract_type.update(active: true)
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to parameters_path, notice: "Tipo de Contratação reativado com sucesso." }
      end
    else
      redirect_to parameters_path, alert: "Erro ao reativar Tipo de Contratação."
    end
  end

  private

  def set_contract_type
    @contract_type = ContractType.find(params[:id])
  end

  def contract_type_params
    params.require(:contract_type).permit(:name, :active)
  end
end
