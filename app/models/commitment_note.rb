# frozen_string_literal: true

class CommitmentNote < ApplicationRecord
  belongs_to :contract
  has_many :invoice_commitment_notes, dependent: :destroy
  has_many :invoices, through: :invoice_commitment_notes
  has_many :payments, through: :invoices

  enum :financial_resource_type, { custeio: 1, investimento: 2 }

  validates :process, presence: true, format: { with: /\A\d+\z/ }, length: { maximum: 16 }
  validates :source_number, presence: true, length: { maximum: 50 }
  validates :action_identifier, presence: true, length: { maximum: 50 }
  validates :document_number, presence: true, uniqueness: true, length: { maximum: 50 }
  validates :commited_value, presence: true, numericality: { greater_than: 0 }
  validates :expense_nature, presence: true, length: { maximum: 50 }
  validates :nature_description, presence: true, length: { maximum: 50 }

  scope :search, lambda { |query|
    return all if query.blank?

    where("document_number ILIKE :query OR source_number ILIKE :query OR process ILIKE :query", query: "%#{query}%")
  }

  scope :in_execution, lambda {
    joins(:contract).merge(Contract.in_execution).distinct
  }

  scope :finished, lambda {
    joins(:contract).merge(Contract.finished).distinct
  }

  scope :expiring, lambda {
    joins(:contract).merge(Contract.expiring).distinct
  }

  validate :reserved_value_cannot_be_greater_than_commited_value

  monetize :commited_value_cents

  def reserved_value
    Money.new(invoice_commitment_notes.sum(:used_value_cents), "BRL")
  end

  def remaining_value
    commited_value - reserved_value
  end

  def to_label
    "#{document_number}.#{source_number}"
  end

  private

  def reserved_value_cannot_be_greater_than_commited_value
    return unless commited_value && reserved_value

    return unless reserved_value > commited_value

    errors.add(:reserved_value, :less_than_or_equal_to_commited_value)
  end
end
