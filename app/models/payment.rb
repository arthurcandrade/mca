class Payment < ApplicationRecord
  belongs_to :contract
  has_many :invoices, dependent: :destroy
  belongs_to :commitment_note

  def invoices_total_paid_value
    invoices.sum(:paid_value)
  end
end
