require 'rails_helper'

RSpec.describe Contract, type: :model do
  describe 'validations' do
    subject { build(:contract) }

    it { is_expected.to validate_presence_of(:start_date) }
    it { is_expected.to validate_presence_of(:end_date) }
    it { is_expected.to validate_presence_of(:contract_type) }
    it { is_expected.to validate_presence_of(:object_name) }
    it { is_expected.to validate_presence_of(:total_value) }
    it { is_expected.to validate_numericality_of(:total_value).is_greater_than(0) }
    it { is_expected.to validate_presence_of(:process) }
  end

  describe 'associations' do
    it { is_expected.to belong_to(:supplier) }
    it { is_expected.to have_many(:payments) }
  end
end
