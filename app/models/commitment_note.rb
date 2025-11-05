class CommitmentNote < ApplicationRecord
  has_many :payments, dependent: :nullify
  
  validates :source_number, presence: true
  validates :action_identifier, presence: true
  validates :document_number, presence: true, uniqueness: true
  validates :commited_value, presence: true, numericality: { greater_than: 0 }
  validates :expense_nature, presence: true
end
