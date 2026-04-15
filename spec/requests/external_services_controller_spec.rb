# frozen_string_literal: true

require "rails_helper"

RSpec.describe ExternalServicesController, type: :request do
  it_behaves_like "a parameters controller" do
    let(:valid_attributes) { { name: "New Unique Name", url: "https://new.com", category: "other", active: "1" } }
  end
end
