class Invoice < ApplicationRecord
  belongs_to :payment
  
  validates :invoice_number, presence: true, uniqueness: true
  validates :start_date, presence: true
  validates :end_date, presence: true
  validates :paid_value, presence: true, numericality: { greater_than: 0 }
  
  validate :end_date_after_start_date
  
  private
  
  def end_date_after_start_date
    return unless start_date && end_date
    
    errors.add(:end_date, 'deve ser posterior à data de início') if end_date < start_date
  end
end
