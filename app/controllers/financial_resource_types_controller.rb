class FinancialResourceTypesController < ApplicationController
  before_action :set_financial_resource_type, only: [ :update, :reactivate ]

  def create
    @financial_resource_type = FinancialResourceType.new(financial_resource_type_params)
    if @financial_resource_type.save
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to parameters_path, notice: "Tipo de Recurso Financeiro criado com sucesso." }
      end
    else
      render turbo_stream: turbo_stream.replace("financial_resource_type_form", partial: "parameters/form", locals: { record: @financial_resource_type, custom_id: "financial_resource_type" })
    end
  end

  def update
    if @financial_resource_type.update(financial_resource_type_params)
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to parameters_path, notice: "Tipo de Recurso Financeiro atualizado com sucesso." }
      end
    else
      render turbo_stream: turbo_stream.replace("financial_resource_type_form_#{@financial_resource_type.id}", partial: "parameters/form", locals: { record: @financial_resource_type, custom_id: "financial_resource_type_#{@financial_resource_type.id}" })
    end
  end

  def reactivate
    if @financial_resource_type.update(active: true)
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to parameters_path, notice: "Tipo de Recurso Financeiro reativado com sucesso." }
      end
    else
      redirect_to parameters_path, alert: "Erro ao reativar Tipo de Recurso Financeiro."
    end
  end

  private

  def set_financial_resource_type
    @financial_resource_type = FinancialResourceType.find(params[:id])
  end

  def financial_resource_type_params
    params.require(:financial_resource_type).permit(:name, :active)
  end
end
