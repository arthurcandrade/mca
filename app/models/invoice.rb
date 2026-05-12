# frozen_string_literal: true

class Invoice < ApplicationRecord
  belongs_to :payment
  has_many :invoice_commitment_notes, dependent: :destroy
  has_many :commitment_notes, through: :invoice_commitment_notes
  has_one :contract, through: :payment

  accepts_nested_attributes_for :invoice_commitment_notes, allow_destroy: true

  validates :identification, presence: true, uniqueness: true, length: { maximum: 64 }
  validates :due_date, presence: true

  def paid_value
    invoice_commitment_notes.reject(&:marked_for_destruction?).sum(Money.new(0, "BRL"), &:used_value)
  end
end
