# frozen_string_literal: true

require "rails_helper"

RSpec.describe Current, type: :model do
  describe ".user" do
    it "sets and gets user" do
      user = create(:user)
      described_class.user = user
      expect(described_class.user).to eq(user)
    end

    it "resets attributes" do
      user = create(:user)
      described_class.user = user
      described_class.reset
      expect(described_class.user).to be_nil
    end
  end
end
