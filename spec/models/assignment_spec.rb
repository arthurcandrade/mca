require 'rails_helper'

RSpec.describe Assignment, type: :model do
  describe 'associations' do
    it { should belong_to(:user) }
    it { should belong_to(:role) }
  end

  describe 'validations' do
    let(:user) { create(:user) }
    let(:role) { create(:role) }
    subject { Assignment.new(user: user, role: role) }

    it { should validate_uniqueness_of(:user_id).scoped_to(:role_id).with_message('has already been assigned to this role') }
  end
end
