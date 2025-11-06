class CommitmentNotesController < ApplicationController
  before_action :set_supplier_contract_and_payment_for_select, only: [ :new, :create, :update, :edit, :show, :destroy ]
  before_action :set_commitment_note, only: [ :show, :edit, :destroy ]

  def index
    @commitment_notes = CommitmentNote.includes(payments: { contract: :supplier })
  end

  def show
    # Se vier da rota independente, busca a commitment_note diretamente
    if params[:supplier_id].blank?
      @commitment_note = CommitmentNote.find(params[:id])
    end
  end

  def new
    if params[:supplier_id].present?
      render :select
    else
      @commitment_note = CommitmentNote.new
    end
  end

  def create
    if params[:supplier_id].present?
      @commitment_note = @payment.build_commitment_note(commitment_note_params)
      success_path = [ @supplier, @contract, @payment, :commitment_note ]
    else
      @commitment_note = CommitmentNote.new(commitment_note_params)
      success_path = @commitment_note
    end

    if @commitment_note.save
      redirect_to success_path, notice: "Nota de Empenho criada com sucesso."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if params[:commitment_note_id].present?
      # Associando nota existente ao pagamento
      @payment.update(commitment_note_id: params[:commitment_note_id])
      redirect_to [ @supplier, @contract, @payment ], notice: "Nota de Empenho associada com sucesso."
    elsif @commitment_note.update(commitment_note_params)
      if params[:supplier_id].present?
        redirect_to [ @supplier, @contract, @payment, :commitment_note ], notice: "Nota de Empenho atualizada com sucesso."
      else
        redirect_to @commitment_note, notice: "Nota de Empenho atualizada com sucesso."
      end
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if params[:supplier_id].present?
      @commitment_note.destroy
      redirect_to [ @supplier, @contract, @payment ], notice: "Nota de Empenho removida com sucesso."
    else
      @commitment_note.destroy
      redirect_to commitment_notes_path, notice: "Nota de Empenho removida com sucesso."
    end
  end

  private

  def set_supplier_contract_and_payment
    @supplier = Supplier.find(params[:supplier_id])
    @contract = @supplier.contracts.find(params[:contract_id])
    @payment = @contract.payments.find(params[:payment_id])
  end

  def set_supplier_contract_and_payment_for_select
    if params[:supplier_id].present?
      @supplier = Supplier.find(params[:supplier_id])
      @contract = @supplier.contracts.find(params[:contract_id])
      @payment = @contract.payments.find(params[:payment_id])
    end
  end

  def set_commitment_note
    if params[:supplier_id].present?
      # No contexto nested, a nota é acessada via pagamento
      @commitment_note = @payment.commitment_note if @payment&.commitment_note
      if @commitment_note.nil?
        redirect_to [ @supplier, @contract, @payment ], alert: "Nota de Empenho não encontrada."
      end
    else
      @commitment_note = CommitmentNote.find(params[:id])
    end
  end

  def commitment_note_params
    params.require(:commitment_note).permit(:source_number, :action_identifier, :document_number,
                                          :reference, :compressed_allocation, :commited_value, :expense_nature)
  end
end
