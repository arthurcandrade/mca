# frozen_string_literal: true

require "rails_helper"

RSpec.shared_examples "a parameterizable model" do
  it { is_expected.to validate_presence_of(:name) }
  it { is_expected.to validate_length_of(:name).is_at_most(50) }
  it { is_expected.to validate_uniqueness_of(:name).case_insensitive }
  it { is_expected.to allow_value(true).for(:active) }
  it { is_expected.to allow_value(false).for(:active) }

  describe "scopes" do
    let!(:active_record) { create(described_class.name.underscore.to_sym, active: true) }
    let!(:inactive_record) { create(described_class.name.underscore.to_sym, active: false) }

    it ".active returns only active records" do
      expect(described_class.active).to include(active_record)
      expect(described_class.active).not_to include(inactive_record)
    end

    it ".inactive returns only inactive records" do
      expect(described_class.inactive).to include(inactive_record)
      expect(described_class.inactive).not_to include(active_record)
    end

    it ".search returns records matching name" do
      expect(described_class.search(active_record.name)).to include(active_record)
    end
  end
end
