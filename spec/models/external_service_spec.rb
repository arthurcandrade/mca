# frozen_string_literal: true

require "rails_helper"

RSpec.describe ExternalService, type: :model do
  describe "validations" do
    subject { build(:external_service) }

    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_length_of(:name).is_at_least(3).is_at_most(16) }
    it { is_expected.to validate_uniqueness_of(:name).case_insensitive }
    it { is_expected.to validate_presence_of(:url) }

    it "allows valid URLs" do
      valid_url = build(:external_service, url: "https://foo.com")
      expect(valid_url).to be_valid
    end

    it "disallows invalid URLs" do
      invalid_url = build(:external_service, url: "not_a_url")
      expect(invalid_url).not_to be_valid
    end
  end

  describe "enums" do
    it { is_expected.to define_enum_for(:category).with_values(hidden: 0, planning: 1, execution: 2, other: 3) }
  end

  describe "Parameterizable behavior" do
    it "has an active scope" do
      active = create(:external_service, active: true)
      inactive = create(:external_service, active: false)

      expect(described_class.active).to include(active)
      expect(described_class.active).not_to include(inactive)
    end
  end

  describe "protection logic" do
    let(:service) { create(:external_service, name: "Old Name", slug: "old-name") }

    it "prevents name change if slug is present and allow_protected_changes is false" do
      service.name = "New Name"
      expect(service).not_to be_valid
      expect(service.errors[:name]).to include("não pode ser alterado para serviços integrados")
    end

    it "allows name change if slug is present but allow_protected_changes is true" do
      service.name = "New Name"
      service.allow_protected_changes = true
      expect(service).to be_valid
    end

    it "allows name change if slug is not present" do
      unintegrated = create(:external_service, name: "Unintegrated", slug: nil)
      unintegrated.name = "New Name"
      expect(unintegrated).to be_valid
    end
  end
end
