# frozen_string_literal: true

class ContractPlansController < ApplicationController
  include Listable

  before_action :set_contract_plan, only: %i[show edit update]

  def index
    authorize ContractPlan
    @contract_plans = policy_scope(ContractPlan).includes(:department, :contract_type, :financial_resource_type)
    @contract_plans = apply_listing_filters(@contract_plans)

    if params[:purpose] == "select"
      render partial: "autocompleter_results", locals: { contract_plans: @contract_plans, frame_id: params[:frame_id] }
      return
    end

    @contract_plans = paginate(@contract_plans)
    @contract_plan = ContractPlan.new(pca_year: Time.current.year)
  end

  def show
    authorize @contract_plan
  end

  def new
    @contract_plan = ContractPlan.new
    @contract_plan.planning_team_members.build if @contract_plan.planning_team_members.empty?
    authorize @contract_plan
  end

  def edit
    @contract_plan.planning_team_members.build if @contract_plan.planning_team_members.empty?
    authorize @contract_plan
  end

  def create
    @contract_plan = ContractPlan.new(contract_plan_params)
    authorize @contract_plan

    if @contract_plan.save
      respond_to do |format|
        format.html { redirect_to @contract_plan, notice: "Plano de Contratação salvo com sucesso." }
        format.turbo_stream
      end
    else
      @contract_plans = policy_scope(ContractPlan).includes(:department, :contract_type, :financial_resource_type)
      @contract_plans = apply_listing_filters(@contract_plans)
      @contract_plans = paginate(@contract_plans)
      render :index, status: :unprocessable_entity
    end
  end

  def update
    authorize @contract_plan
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
    params.expect(
      contract_plan: [ :pca_code, :pca_year, :object_name, :process,
                       :department_id, :description, :justification,
                       :estimated_value, :priority_level, :estimated_date,
                       :pendency_description, :local_description, :contract_type_id,
                       :registration_date, :status, :contract_model,
                       :step, :financial_resource_type_id,
                       { planning_team_members_attributes: %i[id team_member_id plan_role _destroy] } ]
    )
  end
end
