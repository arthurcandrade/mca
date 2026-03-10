class PaymentsController < ApplicationController
  before_action :set_supplier_and_contract
  before_action :set_payment, only: [ :show, :edit, :update, :destroy ]

  def index
    @payments = @contract.payments
  end

  def show
    authorize @payment
    @new_invoice = @payment.invoices.build
  end

  def new
    @payment = @contract.payments.build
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

  def edit
    authorize @payment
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
    params.fetch(:payment, {}).permit(:commitment_note_id)
  end
end
