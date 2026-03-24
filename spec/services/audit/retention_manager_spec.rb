# frozen_string_literal: true

require "rails_helper"

RSpec.describe Audit::RetentionManager do
  describe ".prune_to_year" do
    before do
      # Mocking PostgreSQL existing partitions in the catalog
      allow(ActiveRecord::Base.connection).to receive(:tables).and_return(
        %w[audit_logs audit_logs_2023 audit_logs_2024 audit_logs_2026]
      )

      allow(AuditPartitionDropJob).to receive(:perform_later)

      described_class.prune_to_year(2025)
    end

    it "schedules partitions older than the cutoff year for deletion" do
      # 2023 and 2024 are below the 2025 threshold, therefore they must be queued
      expect(AuditPartitionDropJob).to have_received(:perform_later).with("audit_logs_2023")
      expect(AuditPartitionDropJob).to have_received(:perform_later).with("audit_logs_2024")
    end

    it "preserves partitions equal to or newer than the cutoff year and the root table" do
      # 2026 and the root table must be preserved safely
      expect(AuditPartitionDropJob).not_to have_received(:perform_later).with("audit_logs_2026")
      expect(AuditPartitionDropJob).not_to have_received(:perform_later).with("audit_logs")
    end
  end
end
