class ContractPlansController < ApplicationController
  before_action :set_contract_plan, only: %i[ show edit update ]

  def index
    if params[:purpose] == "select"
      @contract_plans = ContractPlanAutocompleterService.new(params[:q]).call
      render partial: "list_for_select", locals: { contract_plans: @contract_plans }
    else
      @contract_plans = ContractPlan.includes(:contracting_area, :contract_type, :financial_resource_type).order(created_at: :desc)
      @contract_plan = ContractPlan.new(pca_year: Time.current.year)
    end
  end

  def show
  end

  def new
    @contract_plan = ContractPlan.new
  end

  def create
    @contract_plan = ContractPlan.new(contract_plan_params)

    if @contract_plan.save
      respond_to do |format|
        format.html { redirect_to @contract_plan, notice: "Plano de Contratação salvo com sucesso." }
        format.turbo_stream
      end
    else
      @contract_plans = ContractPlan.includes(:contracting_area, :contract_type, :financial_resource_type).order(created_at: :desc)
      render :index, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @contract_plan.update(contract_plan_params)
      respond_to do |format|
        format.html { redirect_to @contract_plan, notice: "Plano de Contratação atualizado com sucesso." }
        format.turbo_stream
      end
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_contract_plan
    @contract_plan = ContractPlan.find(params[:id])
  end

  def contract_plan_params
    params.require(:contract_plan).permit(
      :pca_code, :pca_year, :object_name, :process,
      :contracting_area_id, :description, :justification,
      :estimated_value, :priority_level, :estimated_date,
      :pendency_description, :local_description, :contract_type_id,
      :registration_date, :status, :contract_model,
      :step, :financial_resource_type_id
    )
  end
end
