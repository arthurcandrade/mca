class InvoicesController < ApplicationController
  before_action :set_supplier_contract_and_payment
  before_action :set_invoice, only: [ :show, :edit, :update, :destroy ]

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

  def create
    @invoice = @payment.invoices.build(invoice_params)
    authorize @invoice

    if @invoice.save
      respond_to do |format|
        format.html { redirect_to [ @supplier, @contract, @payment ], notice: "Fatura criada com sucesso." }
        format.turbo_stream
      end
    else
      @new_invoice = @invoice
      render "payments/show", status: :unprocessable_entity
    end
  end

  def edit
    authorize @invoice
  end

  def update
    authorize @invoice
    if @invoice.update(invoice_params)
      respond_to do |format|
        format.html { redirect_to [ @supplier, @contract, @payment ], notice: "Fatura atualizada com sucesso." }
        format.turbo_stream { redirect_to [ @supplier, @contract, @payment ], notice: "Fatura atualizada com sucesso." }
      end
    else
      render "payments/show", status: :unprocessable_entity
    end
  end

  def destroy
    authorize @invoice
    @invoice.destroy!
    redirect_to [ @supplier, @contract, @payment ], notice: "Fatura removida com sucesso."
  end

  private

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
      :invoice_number, :start_date, :end_date, :paid_value, :reference_month,
      invoice_commitment_notes_attributes: [ :id, :commitment_note_id, :used_value, :_destroy ]
    )
  end
end
