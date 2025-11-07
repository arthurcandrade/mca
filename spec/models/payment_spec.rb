require 'rails_helper'

RSpec.describe Payment, type: :model do
  describe 'associations' do
    it { should belong_to(:contract) }
    it { should have_many(:invoices).dependent(:destroy) }
    it { should belong_to(:commitment_note).required }
  end
end
