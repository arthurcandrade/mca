# frozen_string_literal: true

class Invoice < ApplicationRecord
  belongs_to :payment
  has_many :invoice_commitment_notes, dependent: :destroy
  has_many :commitment_notes, through: :invoice_commitment_notes
  has_one :contract, through: :payment

  accepts_nested_attributes_for :invoice_commitment_notes, allow_destroy: true

  enum :status, { pending: 1, paid: 2 }, default: :pending

  validates :identification, presence: true, uniqueness: true, length: { maximum: 64 }
  validates :due_date, presence: true
  validates :status, presence: true

  def paid_value
    invoice_commitment_notes.reject(&:marked_for_destruction?).sum(Money.new(0, "BRL"), &:used_value)
  end

  def computed_status
    return :overdue if pending? && due_date.present? && payment&.notice_date.present? && due_date < payment.notice_date

    status.to_sym
  end
end
