# frozen_string_literal: true

class Payment < ApplicationRecord
  belongs_to :contract
  has_many :invoices, dependent: :destroy
  has_many :invoice_commitment_notes, through: :invoices
  has_many :commitment_notes, through: :invoice_commitment_notes
  scope :in_execution, -> { joins(:contract).merge(Contract.in_execution) }
  scope :finished, -> { joins(:contract).merge(Contract.finished) }
  scope :search, lambda { |query|
    return all if query.blank?

    where("description ILIKE :q or process ILIKE :q", q: "%#{query}%")
  }

  enum :reference_month, {
    janeiro: 1, fevereiro: 2, marco: 3, abril: 4, maio: 5, junho: 6,
    julho: 7, agosto: 8, setembro: 9, outubro: 10, novembro: 11, dezembro: 12
  }

  validates :description, presence: true, length: { maximum: 80 }
  validates :start_date, presence: true
  validates :end_date, presence: true
  validates :reference_month, presence: true
  validates :process, format: { with: /\A\d+\z/ }, length: { maximum: 16 }, allow_blank: true

  validate :end_date_after_start_date

  def invoices_total_paid_value
    Money.new(invoice_commitment_notes.sum(:used_value_cents), "BRL")
  end

  private

  def end_date_after_start_date
    return unless start_date && end_date

    errors.add(:end_date, :after_start_date) if end_date < start_date
  end
end
