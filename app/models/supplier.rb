class Supplier < ApplicationRecord
  has_many :contracts, dependent: :destroy
  
  validates :name, presence: true
  validates :document_identifier, presence: true, uniqueness: true
end
