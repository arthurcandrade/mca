require 'rails_helper'

RSpec.describe ContractModel, type: :model do
  describe 'validations' do
    it 'is valid with a name' do
      expect(build(:contract_model, name: 'Modelo A')).to be_valid
    end

    it 'is invalid without a name' do
      expect(build(:contract_model, name: nil)).not_to be_valid
    end
  end
end
