# frozen_string_literal: true

require "rails_helper"

RSpec.describe SupplierContact, type: :model do
  describe "validations" do
    subject { build(:supplier_contact) }

    it { is_expected.to validate_presence_of(:name) }
  end

  describe "associations" do
    it { is_expected.to belong_to(:supplier) }
  end
end
