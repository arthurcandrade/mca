# frozen_string_literal: true

class CommitmentNotesController < ApplicationController
  include Listable

  before_action :set_supplier_contract_and_payment_for_select, only: %i[new create update edit show destroy]
  before_action :set_commitment_note, only: %i[show edit update destroy]

  def index
    authorize CommitmentNote

    if params[:purpose] == "select"
      render_autocompleter
    else
      render_index
    end
  end

  def show
    @commitment_note = CommitmentNote.find(params[:id]) if params[:supplier_id].blank?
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

  def edit
    authorize @commitment_note
  end

  def create
    @commitment_note = build_commitment_note

    if @commitment_note.save
      respond_to do |format|
        format.html { redirect_to creation_success_path, notice: t(".success") }
        format.turbo_stream
      end
    else
      prepare_index_data
      render :index, status: :unprocessable_content
    end
  end

  def update
    authorize @commitment_note
    return handle_association if @payment

    perform_update
  end

  def perform_update
    if @commitment_note.update(commitment_note_params)
      respond_to_update_success
    else
      handle_update_failure
    end
  end

  def respond_to_update_success
    respond_to do |format|
      format.html { redirect_to update_success_path, notice: t(".success") }
      format.turbo_stream
    end
  end

  def handle_update_failure
    if request.referer&.match?(%r{/commitment_notes(/\?.*|)$})
      prepare_index_data
      render :index, status: :unprocessable_content
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    authorize @commitment_note
    @commitment_note.destroy!
    redirect_to destroy_success_path, notice: t(".success")
  end

  private

  def render_autocompleter
    @commitment_notes = CommitmentNoteAutocompleterService.new(params[:q], contract_id: params[:contract_id]).call
    render partial: "select_results", locals: { commitment_notes: @commitment_notes, query: params[:q] }
  end

  def render_index
    @commitment_notes = policy_scope(CommitmentNote).includes(:contract)
    @commitment_notes = apply_listing_filters(@commitment_notes)
    @commitment_notes = @commitment_notes.where(contract_id: params[:contract_id]) if params[:contract_id].present?
    @commitment_notes = paginate(@commitment_notes)
    @searched_contract = Contract.find_by(id: params[:contract_id]) if params[:contract_id].present?
  end

  def set_supplier_contract_and_payment
    @supplier = Supplier.find(params[:supplier_id])
    @contract = @supplier.contracts.find(params[:contract_id])
    @payment = @contract.payments.find(params[:payment_id])
  end

  def set_supplier_contract_and_payment_for_select
    return if params[:supplier_id].blank?

    @supplier = Supplier.find(params[:supplier_id])
    @contract = @supplier.contracts.find(params[:contract_id])
    @payment = @contract.payments.find(params[:payment_id])
  end

  def set_commitment_note
    @commitment_note = if params[:supplier_id].present?
                         @payment&.commitment_note
                       else
                         CommitmentNote.find(params[:id])
                       end
  end

  def build_commitment_note
    note = if params[:supplier_id].present?
             @payment.build_commitment_note(commitment_note_params)
           else
             CommitmentNote.new(commitment_note_params)
           end
    authorize note
    note
  end

  def creation_success_path
    params[:supplier_id].present? ? [ @supplier, @contract, @payment, :commitment_note ] : @commitment_note
  end

  def update_success_path
    return @commitment_note if request.referer&.match?(%r{/commitment_notes/\d+})

    commitment_notes_path
  end

  def destroy_success_path
    params[:supplier_id].present? ? [ @supplier, @contract, @payment ] : commitment_notes_path
  end

  def handle_association
    if params[:commitment_note_id].present?
      associate_note
    else
      @payment.errors.add(:commitment_note, "deve ser selecionada")
      render :select, status: :unprocessable_content
    end
  end

  def associate_note
    commitment_note = CommitmentNote.find(params[:commitment_note_id])
    if @payment.update(commitment_note: commitment_note)
      respond_to do |format|
        format.html { redirect_to [ @supplier, @contract, @payment ], notice: t(".associated") }
        format.turbo_stream { render :associate }
      end
    else
      render :select, status: :unprocessable_content
    end
  end

  def prepare_index_data
    @commitment_notes = policy_scope(CommitmentNote).includes(:contract)
    @commitment_notes = apply_listing_filters(@commitment_notes)
    @commitment_notes = @commitment_notes.where(contract_id: params[:contract_id]) if params[:contract_id].present?
    @commitment_notes = paginate(@commitment_notes)
    @searched_contract = Contract.find_by(id: params[:contract_id]) if params[:contract_id].present?
  end

  def commitment_note_params
    if params[:commitment_note_id].present?
      { commitment_note_id: params[:commitment_note_id] }
    else
      params.expect(commitment_note: %i[process source_number action_identifier document_number
                                        nature_description financial_resource_type contract_id
                                        commited_value commited_value_cents commited_value_currency
                                        reference expense_nature compressed_allocation])
    end
  end
end
