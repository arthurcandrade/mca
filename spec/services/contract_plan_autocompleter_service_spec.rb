# frozen_string_literal: true

require "rails_helper"

RSpec.describe ContractPlanAutocompleterService do
  describe "#call" do
    let!(:plan_unlinked) { create(:contract_plan, pca_code: "111") }
    let!(:plan_linked) { create(:contract_plan, pca_code: "222") }
    let!(:contract) { create(:contract, contract_plan: plan_linked) }

    it "returns only ContractPlans that have no associated contract" do
      expect(contract).to be_present
      service = described_class.new(nil)
      results = service.call

      expect(results).to include(plan_unlinked)
      expect(results).not_to include(plan_linked)
    end

    it "searches for valid plans avoiding linked ones" do
      service = described_class.new("111")
      results = service.call

      expect(results).to include(plan_unlinked)

      service = described_class.new("222")
      results = service.call

      expect(results).to be_empty
    end
  end
end
