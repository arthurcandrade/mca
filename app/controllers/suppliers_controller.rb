# frozen_string_literal: true

class SuppliersController < ApplicationController
  include Listable

  before_action :set_supplier, only: %i[show edit update]

  def index
    authorize Supplier
    @suppliers = policy_scope(Supplier)
    @suppliers = apply_listing_filters(@suppliers)
    @suppliers = paginate(@suppliers)
  end

  def show
    authorize @supplier
    @new_contract = Contract.new(supplier: @supplier)
  end

  def new
    @supplier = Supplier.new
    authorize @supplier
    @supplier.build_supplier_address
  end

  def edit
    authorize @supplier
  end

  def create
    @supplier = Supplier.new(supplier_params)
    authorize @supplier

    if @supplier.save
      respond_to_save_success(@supplier)
    else
      render_index_failure
    end
  end

  def update
    authorize @supplier
    if @supplier.update(supplier_params)
      respond_to_save_success(suppliers_path)
    else
      handle_update_failure
    end
  end

  private

  def handle_update_failure
    if request.referer&.match?(%r{/suppliers(/\?.*|)$})
      render_index_failure
    else
      render :edit, status: :unprocessable_content
    end
  end

  def respond_to_save_success(target)
    respond_to do |format|
      format.html { redirect_to target, notice: t(".success") }
      format.turbo_stream
    end
  end

  def render_index_failure
    @suppliers = paginate(apply_listing_filters(policy_scope(Supplier)))
    render :index, status: :unprocessable_content
  end

  def set_supplier
    @supplier = Supplier.find(params[:id])
  end

  def supplier_params
    params.require(:supplier).permit(
      :name, :trade, :document_identifier,
      supplier_address_attributes: %i[id postal_code street_address district city state complement]
    )
  end
end
