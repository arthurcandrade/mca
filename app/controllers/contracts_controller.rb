# frozen_string_literal: true

class ContractsController < ApplicationController
  include Listable

  before_action :set_supplier
  before_action :set_contract, only: %i[show edit update destroy]

  def index
    authorize Contract
    @contracts = policy_scope(Contract).includes(:supplier)
    @contracts = @contracts.where(supplier_id: @supplier.id) if @supplier

    @contracts = apply_listing_filters(@contracts)
    @contracts = paginate(@contracts)

    return unless params[:purpose] == "select"

    render partial: "contracts/select_results",
           locals: { contracts: @contracts, frame_id: params[:frame_id], query: params[:q] }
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
      respond_to do |format|
        format.html { redirect_to [ @supplier, @contract ], notice: t(".success") }
        format.turbo_stream
      end
    else
      @new_contract = @contract
      render "suppliers/show", status: :unprocessable_content
    end
  end

  def update
    authorize @contract
    if @contract.update(contract_params)
      respond_to do |format|
        format.html { redirect_to [ @supplier, @contract ], notice: t(".success") }
        format.turbo_stream
      end
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    authorize @contract
    @contract.destroy!
    redirect_to [ @supplier, :contracts ], notice: t(".success")
  end

  private

  def set_supplier
    @supplier = Supplier.find(params[:supplier_id]) if params[:supplier_id]
  end

  def set_contract
    @contract = @supplier.contracts.find(params[:id])
  end

  def contract_params
    params.require(:contract).permit(
      :start_date, :end_date, :contract_type, :object_name, :description,
      :total_value, :process, :notice_number, :limit_date, :monthly_value,
      :additive_term_type, :contract_plan_id,
      management_team_members_attributes: %i[id team_member_id contract_management_role_id _destroy]
    )
  end
end
