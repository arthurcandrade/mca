require 'rails_helper'

RSpec.describe Invoice, type: :model do
  subject { build(:invoice, payment: create(:payment)) }
  
  describe 'associations' do
    it { should belong_to(:payment) }
  end
  
  describe 'validations' do
    it { should validate_presence_of(:invoice_number) }
    it { should validate_uniqueness_of(:invoice_number) }
    it { should validate_presence_of(:start_date) }
    it { should validate_presence_of(:end_date) }
    it { should validate_presence_of(:paid_value) }
    it { should validate_numericality_of(:paid_value).is_greater_than(0) }
    
    it 'validates end_date is after start_date' do
      payment = create(:payment)
      invoice = Invoice.new(
        payment: payment,
        invoice_number: 123,
        start_date: Date.current,
        end_date: Date.current - 1.day,
        paid_value: 1000
      )
      expect(invoice).not_to be_valid
      expect(invoice.errors[:end_date]).to include('deve ser posterior à data de início')
    end
  end
end
