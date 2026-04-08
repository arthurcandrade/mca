# frozen_string_literal: true

class InvoicesController < ApplicationController
  before_action :set_supplier_contract_and_payment
  before_action :set_invoice, only: %i[show edit update destroy]

  def index
    @invoices = @payment.invoices
  end

  def show
    authorize @invoice
  end

  def new
    @invoice = @payment.invoices.build
    authorize @invoice
  end

  def edit
    authorize @invoice
  end

  def create
    @invoice = @payment.invoices.build(invoice_params)
    authorize @invoice

    if @invoice.save
      respond_to { |format| format_save_success(format) }
    else
      render_invoice_failure
    end
  end

  def update
    authorize @invoice
    if @invoice.update(invoice_params)
      respond_to { |format| format_save_success(format) }
    else
      render "payments/show", status: :unprocessable_content
    end
  end

  def destroy
    authorize @invoice
    @invoice.destroy!
    redirect_to [ @supplier, @contract, @payment ], notice: t(".success")
  end

  private

  def render_invoice_failure
    @invoice.invoice_commitment_notes.build if @invoice.invoice_commitment_notes.empty?
    render "payments/show", status: :unprocessable_content
  end

  def format_save_success(format)
    notice = t(".success")
    format.html { redirect_to [ @supplier, @contract, @payment ], notice: notice }
    format.turbo_stream
  end

  def set_supplier_contract_and_payment
    @supplier = Supplier.find(params[:supplier_id])
    @contract = @supplier.contracts.find(params[:contract_id])
    @payment = @contract.payments.find(params[:payment_id])
  end

  def set_invoice
    @invoice = @payment.invoices.find(params[:id])
  end

  def invoice_params
    params.require(:invoice).permit(
      :identification, :start_date, :end_date, :paid_value, :reference_month,
      invoice_commitment_notes_attributes: %i[id commitment_note_id used_value _destroy]
    )
  end
end
