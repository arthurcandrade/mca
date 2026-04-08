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
      respond_to do |format|
        format.html { redirect_to @supplier, notice: t(".success") }
        format.turbo_stream
      end
    else
      @suppliers = policy_scope(Supplier)
      @suppliers = apply_listing_filters(@suppliers)
      @suppliers = paginate(@suppliers)
      render :index, status: :unprocessable_content
    end
  end

  def update
    authorize @supplier
    if @supplier.update(supplier_params)
      respond_to do |format|
        format.html { redirect_to suppliers_path, notice: t(".success") }
        format.turbo_stream
      end
    elsif request.referer&.match?(%r{/suppliers(/\?.*|)$})
      @suppliers = policy_scope(Supplier)
      @suppliers = apply_listing_filters(@suppliers)
      @suppliers = paginate(@suppliers)
      render :index, status: :unprocessable_content
    else
      render :edit, status: :unprocessable_content
    end
  end

  private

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
