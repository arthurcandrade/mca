class Payment < ApplicationRecord
  belongs_to :contract
  has_many :invoices, dependent: :destroy
  belongs_to :commitment_note, optional: true
end
