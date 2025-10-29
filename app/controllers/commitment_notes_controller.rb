class CommitmentNotesController < ApplicationController
  before_action :set_supplier_contract_and_payment
  before_action :set_commitment_note, only: [:show, :edit, :update, :destroy]

  def show
  end

  def new
    @commitment_note = @payment.build_commitment_note
  end

  def create
    @commitment_note = @payment.build_commitment_note(commitment_note_params)
    
    if @commitment_note.save
      redirect_to [@supplier, @contract, @payment, :commitment_note], notice: 'Nota de Empenho criada com sucesso.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @commitment_note.update(commitment_note_params)
      redirect_to [@supplier, @contract, @payment, :commitment_note], notice: 'Nota de Empenho atualizada com sucesso.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @commitment_note.destroy
    redirect_to [@supplier, @contract, @payment], notice: 'Nota de Empenho removida com sucesso.'
  end

  private

  def set_supplier_contract_and_payment
    @supplier = Supplier.find(params[:supplier_id])
    @contract = @supplier.contracts.find(params[:contract_id])
    @payment = @contract.payments.find(params[:payment_id])
  end

  def set_commitment_note
    @commitment_note = @payment.commitment_note
  end

  def commitment_note_params
    params.require(:commitment_note).permit(:source_number, :action_identifier, :document_number, 
                                          :reference, :compressed_allocation, :commited_value, :expense_nature)
  end
end
