require 'rails_helper'

RSpec.describe Supplier, type: :model do
  describe 'validations' do
    subject { build(:supplier) }

    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:document_identifier) }
  end

  describe 'associations' do
    it { is_expected.to have_many(:contracts) }
    it { is_expected.to have_many(:supplier_contacts) }
  end
end
