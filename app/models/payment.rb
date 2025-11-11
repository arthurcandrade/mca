class Payment < ApplicationRecord
  belongs_to :contract
  has_many :invoices, dependent: :destroy
  belongs_to :commitment_note

  validate :commitment_note_remaining_value_cannot_be_lower_than_zero

  def invoices_total_paid_value
    invoices.sum(:paid_value)
  end

  private

  def commitment_note_remaining_value_cannot_be_lower_than_zero
    if commitment_note.remaining_value < invoices_total_paid_value
      errors.add(:commitment_note, "não possui reserva suficiente para o Total das Faturas.")
    end
  end
end
