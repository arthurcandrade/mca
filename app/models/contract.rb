class Contract < ApplicationRecord
  belongs_to :supplier
  has_many :payments, dependent: :destroy
  has_many :invoices, through: :payments

  validates :start_date, presence: true
  validates :end_date, presence: true
  validates :contract_type, presence: true
  validates :object_name, presence: true, length: { in: 3..200 }
  validates :description, presence: true
  validates :total_value, presence: true, numericality: { greater_than: 0 }
  validates :process, presence: true
  validates :monthly_value, numericality: { greater_than: 0 }, allow_blank: true

  validate :end_date_after_start_date

  scope :ordered_by_active_and_process, -> {
    order(Arel.sql("CASE WHEN CURRENT_DATE BETWEEN start_date AND end_date THEN 0 ELSE 1 END"), process: :desc)
  }

  def paid_value
    invoices.sum(:paid_value)
  end

  def active?
    return false unless start_date && end_date
    Date.current.between?(start_date, end_date)
  end

  private

  def end_date_after_start_date
    return unless start_date && end_date

    errors.add(:end_date, "deve ser posterior à data de início") if end_date < start_date
  end
end
