class FinancialResourceType < ApplicationRecord
  validates :name, presence: true
  validates :active, inclusion: { in: [ true, false ] }

  scope :active, -> { where(active: true) }
end
