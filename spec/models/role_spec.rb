# frozen_string_literal: true

require "rails_helper"

RSpec.describe Role, type: :model do
  describe "associations" do
    it { is_expected.to have_many(:assignments).dependent(:destroy) }
    it { is_expected.to have_many(:users).through(:assignments) }
  end

  describe "validations" do
    subject { described_class.new(name: "Test", slug: "test") }

    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:slug) }

    it { is_expected.to validate_uniqueness_of(:slug) }
    it { is_expected.to validate_length_of(:name).is_at_most(20) }
    it { is_expected.to validate_length_of(:slug).is_at_most(20) }
  end
end
