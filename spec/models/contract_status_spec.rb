require 'rails_helper'

RSpec.describe ContractStatus, type: :model do
  describe 'validations' do
    it 'is valid with a name' do
      expect(build(:contract_status, name: 'Status A')).to be_valid
    end

    it 'is invalid without a name' do
      expect(build(:contract_status, name: nil)).not_to be_valid
    end
  end
end
