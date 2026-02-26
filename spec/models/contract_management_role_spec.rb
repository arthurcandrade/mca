require 'rails_helper'

RSpec.describe ContractManagementRole, type: :model do
  describe 'validations' do
    it { is_expected.to validate_presence_of(:name) }

    it "allows true for active" do
      subject.name = "Test"
      subject.active = true
      expect(subject).to be_valid
    end

    it "allows false for active" do
      subject.name = "Test"
      subject.active = false
      expect(subject).to be_valid
    end

    it "does not allow nil for active" do
      subject.name = "Test"
      subject.active = nil
      subject.valid?
      expect(subject.errors[:active]).to include("A situação não está incluída na lista")
    end
  end
end
