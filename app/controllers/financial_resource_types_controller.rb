class FinancialResourceTypesController < ApplicationController
  include Listable
  before_action { authorize :parameter, policy_class: ParameterPolicy }
  before_action :set_financial_resource_type, only: %i[ update reactivate deactivate ]

  def index
    @financial_resource_types = policy_scope(FinancialResourceType, policy_class: ParameterPolicy)
    @financial_resource_types = apply_listing_filters(@financial_resource_types)
    @financial_resource_types = paginate(@financial_resource_types)
  end

  def create
    @financial_resource_type = FinancialResourceType.new(financial_resource_type_params)

    respond_to do |format|
      if @financial_resource_type.save
        format.turbo_stream
      else
        format.turbo_stream { render status: :unprocessable_entity }
      end
    end
  end

  def update
    respond_to do |format|
      if @financial_resource_type.update(financial_resource_type_params)
        format.turbo_stream
      else
        format.turbo_stream { render status: :unprocessable_entity }
      end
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

  def deactivate
    if @financial_resource_type.update(active: false)
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to parameters_path, notice: "Tipo de Recurso Financeiro desativado com sucesso." }
      end
    else
      redirect_to parameters_path, alert: "Erro ao desativar Tipo de Recurso Financeiro."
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
