# frozen_string_literal: true

class ContractsController < ApplicationController
  include Listable

  before_action :set_supplier
  before_action :set_contract, only: %i[show edit update destroy]
  before_action :set_related_records, only: %i[show edit update]

  def index
    authorize Contract
    @contracts = fetch_contracts
    @contracts = apply_listing_filters(@contracts)
    @contracts = paginate(@contracts)

    render_select_results if params[:purpose] == "select"
  end

  def show
    authorize @contract
    @payment = @contract.payments.build
  end

  def new
    @contract = @supplier.contracts.build
    @contract.management_team_members.build if @contract.management_team_members.empty?
    authorize @contract
  end

  def edit
    @contract.management_team_members.build if @contract.management_team_members.empty?
    authorize @contract
  end

  def create
    @contract = @supplier.contracts.build(contract_params)
    authorize @contract

    if @contract.save
      respond_to { |format| format_save_success(format, [ @supplier, @contract ]) }
    else
      render_create_failure
    end
  end

  def update
    authorize @contract
    if @contract.update(contract_params)
      respond_to { |format| format_save_success(format, [ @supplier, @contract ]) }
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    authorize @contract
    @contract.destroy!
    redirect_to [ @supplier, :contracts ], notice: t(".success")
  end

  def render_create_failure
    @contract.management_team_members.build if @contract.management_team_members.empty?
    @new_contract = @contract
    render "suppliers/show", status: :unprocessable_content
  end

  private

  def apply_listing_filters(relation)
    filtered = super
    filtered = filtered.by_department(params[:department_id]) if params[:department_id].present?
    filtered
  end

  def fetch_contracts
    contracts = policy_scope(Contract).includes(:supplier)
    contracts = contracts.where(supplier_id: @supplier.id) if @supplier
    contracts = contracts.where(contract_type: params[:contract_type]) if params[:contract_type].present?
    contracts
  end

  def render_select_results
    render partial: "contracts/select_results",
           locals: { contracts: @contracts, frame_id: params[:frame_id], query: params[:q] }
  end

  def set_supplier
    @supplier = Supplier.find(params[:supplier_id]) if params[:supplier_id]
  end

  def set_contract
    @contract = @supplier.contracts.find(params[:id])
  end

  def set_related_records
    @contracts_by_validity = Contract.where(base_contract_id: @contract.base_contract_id).order(:id)
    @commitment_notes_by_contract = CommitmentNote.where(contract_id: @contract.id).order(:id)
  end

  def contract_params
    params.require(:contract).permit(
      :start_date, :end_date, :contract_type, :object_name, :description,
      :total_value, :process, :notice_number, :limit_date, :monthly_value,
      :additive_term_type, :contract_plan_id, :base_contract_id,
      management_team_members_attributes: %i[id team_member_id contract_management_role_id _destroy]
    )
  end
end
