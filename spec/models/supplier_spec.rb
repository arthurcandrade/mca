require 'rails_helper'

RSpec.describe Supplier, type: :model do
  describe 'associations' do
    it { should have_many(:contracts).dependent(:destroy) }
  end
  
  describe 'validations' do
    it { should validate_presence_of(:name) }
    it { should validate_presence_of(:document_identifier) }
    it { should validate_uniqueness_of(:document_identifier) }
  end
end
