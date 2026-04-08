# frozen_string_literal: true

require "rails_helper"

RSpec.describe Audit::PartitionManager do
  describe ".create_partition_for" do
    let(:year) { 2025 }

    it "executes the correct SQL to create a partition" do
      allow(ActiveRecord::Base.connection).to receive(:execute)
      described_class.create_partition_for(year)
      expect(ActiveRecord::Base.connection).to have_received(:execute).with(/CREATE TABLE IF NOT EXISTS "audit_logs_2025" PARTITION OF audit_logs FOR VALUES FROM \('2025-01-01'\) TO \('2026-01-01'\)/)
    end
  end

  describe ".ensure_next_year_partition!" do
    it "calls create_partition_for with the next year" do
      next_year = Date.current.year + 1
      allow(described_class).to receive(:create_partition_for)
      described_class.ensure_next_year_partition!
      expect(described_class).to have_received(:create_partition_for).with(next_year)
    end
  end
end
