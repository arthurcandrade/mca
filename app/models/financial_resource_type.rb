class FinancialResourceType < ApplicationRecord
  validates :name, presence: true, uniqueness: { case_sensitive: false }
  validates :active, inclusion: { in: [ true, false ] }

  scope :active, -> { where(active: true) }
end
