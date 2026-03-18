class InvoiceCommitmentNote < ApplicationRecord
  belongs_to :invoice
  belongs_to :commitment_note

  validates :used_value, presence: true, numericality: { greater_than: 0 }
  validates :commitment_note_id, uniqueness: { scope: :invoice_id, message: "já está vinculada a esta fatura" }
  validate :check_nested_uniqueness_in_memory
  validate :commitment_note_must_belong_to_same_contract
  validate :used_value_cannot_be_greater_than_remaining_value

  private

  def check_nested_uniqueness_in_memory
    return unless invoice && commitment_note_id.present?

    siblings = invoice.invoice_commitment_notes.reject(&:marked_for_destruction?)
    occurrences = siblings.count { |icn| icn.commitment_note_id == commitment_note_id }

    if occurrences > 1
      errors.add(:commitment_note_id, "já está vinculada a esta fatura")
    end
  end

  def commitment_note_must_belong_to_same_contract
    return unless invoice&.payment&.contract && commitment_note

    # Get all payments associated with this commitment note
    other_payments_with_different_contract = commitment_note.payments.where.not(contract_id: invoice.payment.contract_id)

    if other_payments_with_different_contract.exists?
      errors.add(:commitment_note_id, "não pode pertencer a um contrato diferente do pagamento da fatura")
    end
  end

  def used_value_cannot_be_greater_than_remaining_value
    return unless commitment_note && used_value

    current_remaining = commitment_note.remaining_value
    current_remaining += used_value_was if persisted? && used_value_was.present?

    return if current_remaining >= used_value

    errors.add(:used_value, "não pode ser maior que o valor restante da nota de empenho")
  end
end
