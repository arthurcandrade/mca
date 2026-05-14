# frozen_string_literal: true

require "rails_helper"

RSpec.describe SupplierContact, type: :model do
  describe "validations" do
    subject { build(:supplier_contact) }

    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_length_of(:name).is_at_most(100) }
    it { is_expected.to validate_presence_of(:position) }
    it { is_expected.to validate_length_of(:position).is_at_most(100) }
    it { is_expected.to validate_presence_of(:phone_number) }
    it { is_expected.to validate_length_of(:phone_number).is_at_most(20) }
    it { is_expected.to validate_presence_of(:email_address) }
    it { is_expected.to validate_length_of(:email_address).is_at_most(100) }
    it { is_expected.to allow_value("1234567890").for(:phone_number) }
    it { is_expected.to allow_value("+55 (11) 99999-9999").for(:phone_number) }
    it { is_expected.to allow_value("(76) 57657-5675").for(:phone_number) }
    it { is_expected.not_to allow_value("abc123").for(:phone_number) }
  end

  describe "associations" do
    it { is_expected.to belong_to(:supplier) }
  end
end
