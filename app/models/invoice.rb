class Invoice < ApplicationRecord
  belongs_to :payment
  has_one :commitment_note, through: :payment
  has_one :contract, through: :payment

  validates :invoice_number, presence: true, uniqueness: true
  validates :start_date, presence: true
  validates :end_date, presence: true
  validates :paid_value, presence: true, numericality: { greater_than: 0 }
  validates :reference_month, presence: true

  validate :end_date_after_start_date
  validate :commited_note_remaining_value_cannot_be_lower_than_paid_value

  private

  def end_date_after_start_date
    return unless start_date && end_date

    errors.add(:end_date, "deve ser posterior à data de início") if end_date < start_date
  end

  def commited_note_remaining_value_cannot_be_lower_than_paid_value
    return unless commitment_note && paid_value

    current_remaining = commitment_note.remaining_value
    current_remaining += paid_value_was if persisted? && paid_value_was.present?

    return if current_remaining >= paid_value

    errors.add(:paid_value, "deve ser menor ou igual ao restante da Nota de Empenho")
  end
end
