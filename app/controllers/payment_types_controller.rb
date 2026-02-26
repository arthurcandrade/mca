class PaymentTypesController < ApplicationController
  before_action :set_payment_type, only: [ :update ]

  def create
    @payment_type = PaymentType.new(payment_type_params)
    if @payment_type.save
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to parameters_path, notice: "Tipo de Pagamento criado com sucesso." }
      end
    else
      render turbo_stream: turbo_stream.replace("payment_type_form", partial: "parameters/form", locals: { record: @payment_type, custom_id: "payment_type" })
    end
  end

  def update
    if @payment_type.update(payment_type_params)
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to parameters_path, notice: "Tipo de Pagamento atualizado com sucesso." }
      end
    else
      render turbo_stream: turbo_stream.replace("payment_type_form_#{@payment_type.id}", partial: "parameters/form", locals: { record: @payment_type, custom_id: "payment_type_#{@payment_type.id}" })
    end
  end

  private

  def set_payment_type
    @payment_type = PaymentType.find(params[:id])
  end

  def payment_type_params
    params.require(:payment_type).permit(:name, :active)
  end
end
