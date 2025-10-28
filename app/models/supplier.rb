class Supplier < ApplicationRecord
  validates :name, presence: true
  validates :document_identifier, presence: true, uniqueness: true
end
