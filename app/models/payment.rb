class Payment < ApplicationRecord
  belongs_to :contract
  has_many :invoices, dependent: :destroy
  has_one :commitment_note, dependent: :destroy
end
