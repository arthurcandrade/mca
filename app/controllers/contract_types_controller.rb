class ContractTypesController < ApplicationController
  include Listable
  before_action { authorize :parameter, policy_class: ParameterPolicy }
  before_action :set_contract_type, only: %i[ update reactivate deactivate ]

  def index
    @contract_types = policy_scope(ContractType, policy_class: ParameterPolicy)
    @contract_types = apply_listing_filters(@contract_types)
    @contract_types = paginate(@contract_types)
  end

  def create
    @contract_type = ContractType.new(contract_type_params)
    respond_to do |format|
      if @contract_type.save
        format.turbo_stream
      else
        format.turbo_stream { render status: :unprocessable_entity }
      end
    end
  end

  def update
    respond_to do |format|
      if @contract_type.update(contract_type_params)
        format.turbo_stream
      else
        format.turbo_stream { render status: :unprocessable_entity }
      end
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

  def deactivate
    if @contract_type.update(active: false)
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to parameters_path, notice: "Tipo de Contratação desativado com sucesso." }
      end
    else
      redirect_to parameters_path, alert: "Erro ao desativar Tipo de Contratação."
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
