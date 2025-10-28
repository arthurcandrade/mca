class Contract < ApplicationRecord
  belongs_to :supplier
  has_many :payments, dependent: :destroy
  
  validates :start_date, presence: true
  validates :end_date, presence: true
  validates :contract_type, presence: true
  validates :object_name, presence: true
  validates :total_value, presence: true, numericality: { greater_than: 0 }
  validates :process, presence: true
  validates :monthly_value, numericality: { greater_than: 0 }, allow_blank: true

  validate :end_date_after_start_date

  private

  def end_date_after_start_date
    return unless start_date && end_date

    errors.add(:end_date, "deve ser posterior à data de início") if end_date < start_date
  end
end
