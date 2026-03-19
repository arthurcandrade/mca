class Payment < ApplicationRecord
  belongs_to :contract
  has_many :invoices, dependent: :destroy
  has_many :invoice_commitment_notes, through: :invoices
  has_many :commitment_notes, through: :invoice_commitment_notes

  validates :description, presence: true, length: { maximum: 100 }

  def invoices_total_paid_value
    Money.new(invoice_commitment_notes.sum(:used_value_cents), "BRL")
  end
end
