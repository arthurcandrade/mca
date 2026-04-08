# frozen_string_literal: true

require "rails_helper"

RSpec.describe ApplicationRecord, type: :model do
  describe "associations" do
    it "has many audit_logs" do
      supplier = create(:supplier)
      # The trigger already creates one audit log
      expect(supplier.audit_logs.count).to eq(1)
    end

    it "filters audit_logs by class table name" do
      supplier = create(:supplier)
      contract = create(:contract)

      # Triggers create at least one for each
      expect(supplier.audit_logs.pluck(:item_type)).to all(eq("suppliers"))
      expect(contract.audit_logs.pluck(:item_type)).to all(eq("contracts"))
    end
  end
end
