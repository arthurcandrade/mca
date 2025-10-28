require 'rails_helper'

RSpec.describe Contract, type: :model do
  describe 'associations' do
    it { should belong_to(:supplier) }
    it { should have_many(:payments).dependent(:destroy) }
  end
  
  describe 'validations' do
    it { should validate_presence_of(:start_date) }
    it { should validate_presence_of(:end_date) }
    it { should validate_presence_of(:contract_type) }
    it { should validate_presence_of(:object_name) }
    it { should validate_presence_of(:total_value) }
    it { should validate_presence_of(:process) }
    it { should validate_numericality_of(:total_value).is_greater_than(0) }
    it { should allow_value(nil).for(:monthly_value) }
    it { should allow_value(100.50).for(:monthly_value) }
    it { should_not allow_value(0).for(:monthly_value) }
    it { should_not allow_value(-10).for(:monthly_value) }
    
    it 'validates end_date is after start_date' do
      contract = Contract.new(
        start_date: Date.current,
        end_date: Date.current - 1.day,
        contract_type: 'Tipo A',
        object_name: 'Objeto teste',
        total_value: 1000,
        process: 'PROC123'
      )
      expect(contract).not_to be_valid
      expect(contract.errors[:end_date]).to include('deve ser posterior à data de início')
    end
  end
end
