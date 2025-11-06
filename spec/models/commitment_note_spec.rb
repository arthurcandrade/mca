require 'rails_helper'

RSpec.describe CommitmentNote, type: :model do
  subject { build(:commitment_note) }
  
  describe 'associations' do
    it { should have_many(:payments) }
  end
  
  describe 'validations' do
    it { should validate_presence_of(:source_number) }
    it { should validate_presence_of(:action_identifier) }
    it { should validate_presence_of(:document_number) }
    it { should validate_uniqueness_of(:document_number) }
    it { should validate_presence_of(:commited_value) }
    it { should validate_numericality_of(:commited_value).is_greater_than(0) }
    it { should validate_presence_of(:expense_nature) }
  end
end
