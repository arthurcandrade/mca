# frozen_string_literal: true

require "rails_helper"

RSpec.describe ContractManagementRolePolicy do
  it "inherits from ParameterPolicy" do
    expect(described_class.superclass).to eq(ParameterPolicy)
  end
end
