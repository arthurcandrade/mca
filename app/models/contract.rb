# frozen_string_literal: true

class Contract < ApplicationRecord
  belongs_to :supplier
  belongs_to :contract_plan, optional: true
  has_many :management_team_members, lambda {
    order(:contract_management_role_id, :team_member_id)
  }, dependent: :destroy, inverse_of: :contract
  accepts_nested_attributes_for :management_team_members, allow_destroy: true, reject_if: :all_blank

  has_many :payments, dependent: :destroy
  has_many :invoices, through: :payments

  enum :contract_type, {
    contrato_base: 1, aditivo_1: 2, aditivo_2: 3, aditivo_3: 4, aditivo_4: 5,
    aditivo_5: 6, aditivo_6: 7, aditivo_7: 8, aditivo_8: 9, aditivo_9: 10, aditivo_10: 11
  }

  enum :additive_term_type, {
    prorrogacao_vigencia: 1, reajuste_contratual: 2
  }

  monetize :total_value_cents
  monetize :monthly_value_cents

  validates :start_date, presence: true
  validates :end_date, presence: true
  validates :contract_type, presence: true
  validates :object_name, presence: true, length: { maximum: 80 }
  validates :description, presence: true, length: { maximum: 1024 }
  validates :process, presence: true, length: { maximum: 16 }
  validates :notice_number, presence: true, length: { maximum: 16 }
  validates :total_value, presence: true, numericality: { greater_than: 0 }
  validates :monthly_value, numericality: { greater_than: 0 }, allow_nil: true

  validate :end_date_after_start_date
  validate :additive_term_type_presence
  validate :total_value_greater_than_monthly_value

  scope :in_execution, -> { where("CURRENT_DATE BETWEEN contracts.start_date AND contracts.end_date") }
  scope :expiring, -> { where("CURRENT_DATE BETWEEN (contracts.end_date - INTERVAL '60 days') AND contracts.end_date") }
  scope :finished, -> { where("CURRENT_DATE > contracts.end_date") }

  scope :ordered_by_active_and_process, lambda {
    order(Arel.sql("CASE WHEN CURRENT_DATE BETWEEN start_date AND end_date THEN 0 ELSE 1 END"), process: :desc)
  }

  scope :search, lambda { |query|
    return all if query.blank?

    where("object_name ILIKE :q OR process ILIKE :q", q: "%#{query}%")
  }

  def paid_value
    Money.new(invoices.joins(:invoice_commitment_notes).sum(:used_value_cents), "BRL")
  end

  def active?
    return false unless start_date && end_date

    Date.current.between?(start_date, end_date)
  end

  def expiring?
    return false unless end_date

    Date.current.between?(end_date - 60.days, end_date)
  end

  def finished?
    return false unless end_date

    Date.current > end_date
  end

  def status
    if expiring?
      :expiring
    elsif active?
      :active
    else
      :finished
    end
  end

  def full_contract_type_name
    base_name = I18n.t("enums.contract.contract_type.#{contract_type}")

    if contrato_base? || additive_term_type.blank?
      base_name
    else
      complement = I18n.t("enums.contract.additive_term_type.#{additive_term_type}")
      "#{base_name} - #{complement}"
    end
  end

  private

  def end_date_after_start_date
    return unless start_date && end_date

    errors.add(:end_date, :after_start_date) if end_date < start_date
  end

  def additive_term_type_presence
    if contrato_base? && additive_term_type.present?
      errors.add(:additive_term_type, :invalid_for_base)
    elsif !contrato_base? && additive_term_type.blank?
      errors.add(:additive_term_type, :required_for_additive)
    end
  end

  def total_value_greater_than_monthly_value
    return unless total_value_cents.positive? && monthly_value_cents.positive? && monthly_value > total_value

    errors.add(:monthly_value, :too_high)
  end
end
