require 'rails_helper'

RSpec.describe FinancialResourceType, type: :model do
  describe 'validations' do
    it 'is valid with a name' do
      expect(build(:financial_resource_type, name: 'Recurso A')).to be_valid
    end

    it 'is invalid without a name' do
      expect(build(:financial_resource_type, name: nil)).not_to be_valid
    end
  end
end
