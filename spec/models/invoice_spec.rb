require 'rails_helper'

RSpec.describe Invoice, type: :model do
  describe 'validations' do
    subject { build(:invoice) }

    it { is_expected.to validate_presence_of(:paid_value) }
    it { is_expected.to validate_numericality_of(:paid_value).is_greater_than(0) }
  end

  describe 'associations' do
    it { is_expected.to belong_to(:payment) }

    it { is_expected.to have_one(:contract).through(:payment) }
  end
end
