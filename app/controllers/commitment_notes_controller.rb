class CommitmentNotesController < ApplicationController
  include Listable

  before_action :set_supplier_contract_and_payment_for_select, only: [ :new, :create, :update, :edit, :show, :destroy ]
  before_action :set_commitment_note, only: [ :show, :edit, :update, :destroy ]

  def index
    authorize CommitmentNote

    if params[:purpose] == "select"
      @commitment_notes = CommitmentNoteAutocompleterService.new(params[:q]).call
      render partial: "list_for_select", locals: { commitment_notes: @commitment_notes }
    else
      @commitment_notes = policy_scope(CommitmentNote).includes(invoices: { payment: { contract: :supplier } })
      @commitment_notes = apply_listing_filters(@commitment_notes)
      @commitment_notes = paginate(@commitment_notes)
    end
  end

  def show
    if params[:supplier_id].blank?
      @commitment_note = CommitmentNote.find(params[:id])
    end
    authorize @commitment_note
    @new_commitment_note = CommitmentNote.new
  end

  def new
    if params[:supplier_id].present?
      render :select
    else
      @commitment_note = CommitmentNote.new
      authorize @commitment_note
    end
  end

  def create
    if params[:supplier_id].present?
      @commitment_note = @payment.build_commitment_note(commitment_note_params)
      authorize @commitment_note
      success_path = [ @supplier, @contract, @payment, :commitment_note ]
    else
      @commitment_note = CommitmentNote.new(commitment_note_params)
      authorize @commitment_note
      success_path = @commitment_note
    end

    if @commitment_note.save
      respond_to do |format|
        format.html { redirect_to success_path, notice: "Nota de Empenho criada com sucesso." }
        format.turbo_stream
      end
    else
      @commitment_notes = policy_scope(CommitmentNote).includes(:financial_resource_type)
      @commitment_notes = apply_listing_filters(@commitment_notes)
      @commitment_notes = paginate(@commitment_notes)
      render :index, status: :unprocessable_entity
    end
  end

  def edit
    authorize @commitment_note
  end

  def update
    authorize @commitment_note
    # Handle commitment note association
    if @payment
      if params[:commitment_note_id].present?
        commitment_note = CommitmentNote.find(params[:commitment_note_id])
        if @payment.update(commitment_note: commitment_note)
          respond_to do |format|
            format.html { redirect_to [ @supplier, @contract, @payment ], notice: "Nota de Empenho associada com sucesso." }
            format.turbo_stream do
              render :associate
            end
          end
          return
        else
          render :select, status: :unprocessable_entity
          return
        end
      else
         # Case where user submits without selecting
         @payment.errors.add(:commitment_note, "deve ser selecionada")
         render :select, status: :unprocessable_entity
         return
      end
    end

    came_from_show = request.referer&.match?(%r{/commitment_notes/\d+})

    if @commitment_note.update(commitment_note_params)
      respond_to do |format|
        format.html do
          if came_from_show
            redirect_to @commitment_note, notice: "Nota de Empenho atualizada com sucesso."
          else
            redirect_to commitment_notes_path, notice: "Nota de Empenho atualizada com sucesso."
          end
        end
        format.turbo_stream do
          came_from_show ? render(:update_show) : render(:update)
        end
      end
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @commitment_note
    if params[:supplier_id].present?
      @commitment_note.destroy!
      redirect_to [ @supplier, @contract, @payment ], notice: "Nota de Empenho removida com sucesso."
    else
      @commitment_note.destroy!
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
    @commitment_note = if params[:supplier_id].present?
                        @payment&.commitment_note
    else
                        CommitmentNote.find(params[:id])
    end
  end

  def commitment_note_params
    if params[:commitment_note_id].present?
      { commitment_note_id: params[:commitment_note_id] }
    else
      params.require(:commitment_note).permit(:process, :source_number, :action_identifier, :document_number,
                                            :reference, :compressed_allocation, :commited_value, :expense_nature,
                                            :nature_description, :financial_resource_type_id)
    end
  end
end
