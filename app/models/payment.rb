class Payment < ApplicationRecord
  belongs_to :contract
  belongs_to :commitment_note
  has_many :invoices, dependent: :destroy

  validate :commitment_note_remaining_value_cannot_be_lower_than_zero
  validate :contract_valid_for_commitment_note, if: :commitment_note_changed?

  def invoices_total_paid_value
    invoices.sum(:paid_value)
  end

  private

  def commitment_note_remaining_value_cannot_be_lower_than_zero
    return unless commitment_note

    if commitment_note.remaining_value < invoices_total_paid_value
      errors.add(:commitment_note, "não possui reserva suficiente para o Total das Faturas.")
    end
  end

  def contract_valid_for_commitment_note
    return unless commitment_note

    other_payments_with_different_contract = commitment_note.payments.where.not(contract_id: contract_id)

    if other_payments_with_different_contract.exists?
      errors.add(:commitment_note, "possui Pagamentos em outro Contrato.")
    end
  end
end
