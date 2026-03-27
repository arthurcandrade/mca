# frozen_string_literal: true

class Invoice < ApplicationRecord
  belongs_to :payment
  has_many :invoice_commitment_notes, dependent: :destroy
  has_many :commitment_notes, through: :invoice_commitment_notes
  has_one :contract, through: :payment

  accepts_nested_attributes_for :invoice_commitment_notes, allow_destroy: true

  enum :reference_month, {
    janeiro: 1, fevereiro: 2, marco: 3, abril: 4, maio: 5, junho: 6,
    julho: 7, agosto: 8, setembro: 9, outubro: 10, novembro: 11, dezembro: 12
  }

  validates :identification, presence: true, uniqueness: true, length: { maximum: 64 }
  validates :start_date, presence: true
  validates :end_date, presence: true
  validates :reference_month, presence: true

  validate :end_date_after_start_date

  def paid_value
    invoice_commitment_notes.reject(&:marked_for_destruction?).sum(Money.new(0, "BRL"), &:used_value)
  end

  private

  def end_date_after_start_date
    return unless start_date && end_date

    errors.add(:end_date, :after_start_date) if end_date < start_date
  end
end
