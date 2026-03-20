# frozen_string_literal: true

require "rails_helper"

RSpec.describe Assignment, type: :model do
  describe "associations" do
    it { is_expected.to belong_to(:user) }
    it { is_expected.to belong_to(:role) }
  end

  describe "validations" do
    subject { described_class.new(user: user, role: role) }

    let(:user) { create(:user) }
    let(:role) { create(:role) }

    it {
      expect(subject).to validate_uniqueness_of(:user_id).scoped_to(:role_id).with_message("has already been assigned to this role")
    }
  end
end
