# frozen_string_literal: true

class PaymentsController < ApplicationController
  include Listable

  before_action :set_supplier_and_contract, except: [ :index ]
  before_action :set_payment, only: %i[show edit update destroy]

  def index
    authorize Payment
    @payments = policy_scope(Payment).includes(contract: :supplier)

    set_contract_context if params[:contract_id].present?

    @payments = filter_by_invoice_dates(@payments)
    @payments = apply_listing_filters(@payments)
    @payments = paginate(@payments)
  end

  def show
    authorize @payment
    @new_invoice = @payment.invoices.build
  end

  def new
    @payment = @contract.payments.build
    authorize @payment
  end

  def edit
    authorize @payment
  end

  def create
    @payment = @contract.payments.build(payment_params)
    authorize @payment

    if @payment.save
      redirect_to contract_payments_path(@contract), notice: t(".success")
    else
      @payments = apply_listing_filters(@contract.payments.includes(contract: :supplier))
      @payments = paginate(@payments)
      render :index, status: :unprocessable_content
    end
  end

  def update
    authorize @payment
    if @payment.update(payment_params)
      redirect_to [ @supplier, @contract, @payment ], notice: t(".success")
    else
      @payment.reload
      @new_invoice = @payment.invoices.build
      render :show, status: :unprocessable_content
    end
  end

  def destroy
    authorize @payment
    @payment.destroy!
    redirect_to [ @supplier, @contract ], notice: t(".success")
  end

  private

  def set_contract_context
    @contract = Contract.find(params[:contract_id])
    @supplier = @contract.supplier
    @payments = @payments.where(contract_id: @contract.id)
    @payment = @contract.payments.build
  end

  def set_supplier_and_contract
    @supplier = Supplier.find(params[:supplier_id])
    @contract = @supplier.contracts.find(params[:contract_id])
  end

  def set_payment
    @payment = @contract.payments.find(params[:id])
  end

  def payment_params
    params.expect(payment: %i[description start_date end_date reference_month process dispatch notice_date])
  end

  def filter_by_invoice_dates(query)
    start_dt = params[:start_date]
    end_dt = params[:end_date]
    return query if start_dt.blank? && end_dt.blank?

    query = query.where(start_date: start_dt..) if start_dt.present?
    query = query.where(end_date: ..end_dt) if end_dt.present?
    query
  end
end
