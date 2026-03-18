class Contract < ApplicationRecord
  belongs_to :supplier
  belongs_to :contract_plan, optional: true
  has_many :management_team_members, dependent: :destroy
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

  validates :start_date, presence: true
  validates :end_date, presence: true
  validates :contract_type, presence: true
  validates :object_name, presence: true, length: { in: 3..200 }
  validates :description, presence: true
  validates :process, presence: true
  validates :total_value, presence: true, numericality: { greater_than: 0 }
  validates :monthly_value, numericality: { greater_than: 0 }, allow_blank: true

  validate :end_date_after_start_date
  validate :additive_term_type_presence
  validate :total_and_monthly_value_relationship

  scope :ordered_by_active_and_process, -> {
    order(Arel.sql("CASE WHEN CURRENT_DATE BETWEEN start_date AND end_date THEN 0 ELSE 1 END"), process: :desc)
  }

  def paid_value
    invoices.joins(:invoice_commitment_notes).sum(:used_value)
  end

  def active?
    return false unless start_date && end_date
    Date.current.between?(start_date, end_date)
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

    errors.add(:end_date, "deve ser posterior à data de início") if end_date < start_date
  end

  def additive_term_type_presence
    if contrato_base? && additive_term_type.present?
      errors.add(:additive_term_type, "não deve ser preenchido para Contrato Base")
    elsif !contrato_base? && additive_term_type.blank?
      errors.add(:additive_term_type, "deve ser informado para Termos Aditivos")
    end
  end

  def total_and_monthly_value_relationship
    return unless total_value.present? && monthly_value.present?

    if monthly_value > total_value
      errors.add(:monthly_value, "não pode ser maior que o valor total")
    elsif !total_value.modulo(monthly_value).zero?
      errors.add(:monthly_value, "deve ser um divisor exato do valor total")
    end
  end
end
