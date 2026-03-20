# frozen_string_literal: true

class Payment < ApplicationRecord
  belongs_to :contract
  has_many :invoices, dependent: :destroy
  has_many :invoice_commitment_notes, through: :invoices
  has_many :commitment_notes, through: :invoice_commitment_notes
  scope :in_execution, -> { joins(:contract).merge(Contract.in_execution) }
  scope :finished, -> { joins(:contract).merge(Contract.finished) }
  scope :search, lambda { |query|
    return all if query.blank?

    where("description ILIKE :q", q: "%#{query}%")
  }

  validates :description, presence: true, length: { maximum: 100 }

  def invoices_total_paid_value
    Money.new(invoice_commitment_notes.sum(:used_value_cents), "BRL")
  end
end
