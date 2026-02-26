class PaymentType < ApplicationRecord
  has_many :commitment_notes, dependent: :restrict_with_error

  validates :name, presence: true
  validates :active, inclusion: { in: [ true, false ] }

  scope :active, -> { where(active: true) }
end
