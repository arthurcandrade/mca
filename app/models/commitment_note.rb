class CommitmentNote < ApplicationRecord
  has_many :payments, dependent: :nullify
  has_many :invoices, through: :payments

  validates :process, presence: true
  validates :source_number, presence: true
  validates :action_identifier, presence: true
  validates :document_number, presence: true, uniqueness: true
  validates :commited_value, presence: true, numericality: { greater_than: 0 }
  validates :expense_nature, presence: true

  validate :reserved_value_cannot_be_greater_than_commited_value

  def reserved_value
    invoices.sum(:paid_value)
  end

  def remaining_value
    commited_value - reserved_value
  end

  private

  def reserved_value_cannot_be_greater_than_commited_value
    return unless commited_value && reserved_value

    if reserved_value > commited_value
      errors.add(:reserved_value, :less_than_or_equal_to_commited_value)
    end
  end
end
