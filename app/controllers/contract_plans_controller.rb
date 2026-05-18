# frozen_string_literal: true

class ContractPlansController < ApplicationController
  include Listable

  before_action :set_contract_plan, only: %i[show edit update]

  def index
    authorize ContractPlan
    @contract_plans = policy_scope(ContractPlan).includes(:department, :contract_type)
    @contract_plans = apply_listing_filters(@contract_plans)

    return if render_select_results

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
      respond_to_create_success
    else
      handle_create_error
    end
  end

  def update
    authorize @contract_plan
    if @contract_plan.update(contract_plan_params)
      respond_to_create_success
    else
      handle_update_error
    end
  end

  private

  def apply_listing_filters(relation)
    filtered = super
    apply_pca_filters(filtered)
  end

  def apply_pca_filters(relation)
    relation = relation.by_department(params[:department_id]) if params[:department_id].present?
    apply_step_and_year_filters(relation)
  end

  def apply_step_and_year_filters(relation)
    relation = relation.where(step: params[:step]) if params[:step].present?
    relation = relation.where(pca_year: params[:pca_year]) if params[:pca_year].present?
    relation
  end

  def apply_sorting(relation)
    if params[:sort].blank?
      relation.order(pca_year: :desc, pca_code: :desc)
    else
      super
    end
  end

  def respond_to_create_success
    respond_to do |format|
      format.html { redirect_to @contract_plan, notice: t(".success") }
      format.turbo_stream
    end
  end

  def handle_create_error
    @contract_plan.planning_team_members.build if @contract_plan.planning_team_members.empty?
    load_contract_plans
    render :index, status: :unprocessable_content
  end

  def load_contract_plans
    @contract_plans = policy_scope(ContractPlan).includes(:department, :contract_type)
    @contract_plans = apply_listing_filters(@contract_plans)
    @contract_plans = paginate(@contract_plans)
  end

  def handle_update_error
    @contract_plan.planning_team_members.build if @contract_plan.planning_team_members.empty?

    if request.referer&.match?(%r{/contract_plans(/\?.*|)$})
      load_contract_plans
      render :index, status: :unprocessable_content
    else
      render :edit, status: :unprocessable_content
    end
  end

  def set_contract_plan
    @contract_plan = ContractPlan.find(params[:id])
  end

  def contract_plan_params
    params.require(:contract_plan).permit(
      :pca_code, :pca_year, :object_name, :process,
      :department_id, :description, :justification, :loa_reference,
      :estimated_value, :priority_level, :estimated_date,
      :pendency_description, :local_description, :contract_type_id,
      :registration_date, :status, :contract_model,
      :step, :financial_resource_type,
      *step_fields,
      planning_team_members_attributes: %i[id team_member_id plan_role _destroy]
    )
  end

  def step_fields
    %i[dod_step dod_step_range etp_step etp_step_range ar_step ar_step_range
       tr_step tr_step_range am_step am_step_range]
  end

  def render_select_results
    return unless params[:purpose] == "select"

    @contract_plans = @contract_plans.available(params[:current_contract_id])
    render partial: "select_results", locals: {
      contract_plans: @contract_plans,
      frame_id: params[:frame_id],
      query: params[:q]
    }
  end
end
