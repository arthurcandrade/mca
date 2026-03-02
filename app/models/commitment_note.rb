class CommitmentNote < ApplicationRecord
  belongs_to :financial_resource_type
  has_many :payments, dependent: :nullify
  has_many :invoices, through: :payments

  validates :process, presence: true
  validates :source_number, presence: true
  validates :action_identifier, presence: true
  validates :document_number, presence: true, uniqueness: true
  validates :commited_value, presence: true, numericality: { greater_than: 0 }
  validates :expense_nature, presence: true
  validates :nature_description, presence: true

  scope :search, ->(query) {
    return all if query.blank?

    where("document_number ILIKE :query OR source_number ILIKE :query OR process ILIKE :query", query: "%#{query}%")
  }

  validate :reserved_value_cannot_be_greater_than_commited_value

  def reserved_value
    invoices.sum(:paid_value)
  end

  def remaining_value
    commited_value - reserved_value
  end

  def to_label
    "#{document_number} - #{source_number} (#{ActionController::Base.helpers.number_to_currency(remaining_value)})"
  end

  private

  def reserved_value_cannot_be_greater_than_commited_value
    return unless commited_value && reserved_value

    if reserved_value > commited_value
      errors.add(:reserved_value, :less_than_or_equal_to_commited_value)
    end
  end
end
