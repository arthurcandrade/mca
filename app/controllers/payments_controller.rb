# frozen_string_literal: true

class PaymentsController < ApplicationController
  include Listable

  before_action :set_supplier_and_contract, except: [ :index ]
  before_action :set_payment, only: %i[show edit update destroy]

  def index
    authorize Payment
    @payments = policy_scope(Payment).includes(contract: :supplier)

    # Filter by contract if provided (works for both nested route and query param)
    @payments = @payments.where(contract_id: params[:contract_id]) if params[:contract_id].present?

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
      respond_to do |format|
        format.html { redirect_to [ @supplier, @contract, @payment ], notice: "Pagamento criado com sucesso." }
        format.turbo_stream
      end
    else
      render "contracts/show", status: :unprocessable_entity
    end
  end

  def update
    authorize @payment
    if @payment.update(payment_params)
      redirect_to [ @supplier, @contract, @payment ], notice: "Pagamento atualizado com sucesso."
    else
      @new_invoice = @payment.invoices.build
      render :show, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @payment
    @payment.destroy!
    redirect_to [ @supplier, @contract ], notice: "Pagamento removido com sucesso."
  end

  private

  def set_supplier_and_contract
    @supplier = Supplier.find(params[:supplier_id])
    @contract = @supplier.contracts.find(params[:contract_id])
  end

  def set_payment
    @payment = @contract.payments.find(params[:id])
  end

  def payment_params
    params.expect(payment: [ :description ])
  end
end
