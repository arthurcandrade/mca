# frozen_string_literal: true

require "rails_helper"

RSpec.describe JobTitlePolicy do
  it "inherits from ParameterPolicy" do
    expect(described_class.superclass).to eq(ParameterPolicy)
  end
end
