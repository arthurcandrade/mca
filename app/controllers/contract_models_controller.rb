class ContractModelsController < ApplicationController
  before_action :set_contract_model, only: [ :update ]

  def create
    @contract_model = ContractModel.new(contract_model_params)
    if @contract_model.save
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to parameters_path, notice: "Modelo de Contrato criado com sucesso." }
      end
    else
      render turbo_stream: turbo_stream.replace("contract_model_form", partial: "parameters/form", locals: { record: @contract_model, custom_id: "contract_model" })
    end
  end

  def update
    if @contract_model.update(contract_model_params)
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to parameters_path, notice: "Modelo de Contrato atualizado com sucesso." }
      end
    else
      render turbo_stream: turbo_stream.replace("contract_model_form_#{@contract_model.id}", partial: "parameters/form", locals: { record: @contract_model, custom_id: "contract_model_#{@contract_model.id}" })
    end
  end

  private

  def set_contract_model
    @contract_model = ContractModel.find(params[:id])
  end

  def contract_model_params
    params.require(:contract_model).permit(:name, :active)
  end
end
