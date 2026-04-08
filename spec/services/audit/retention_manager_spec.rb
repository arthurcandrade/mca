# frozen_string_literal: true

require "rails_helper"

RSpec.describe Audit::RetentionManager do
  describe ".prune_to_year" do
    let(:cutoff_year) { 2024 }

    before do
      allow(ActiveRecord::Base.connection).to receive(:tables).and_return(
        %w[users contracts audit_logs_2023 audit_logs_2024 audit_logs_2025]
      )
    end

    it "enqueues a job to drop partitions older than the cutoff year" do
      # In our mock: 2023 is older than 2024
      expect(AuditPartitionDropJob).to receive(:perform_later).with("audit_logs_2023")
      expect(AuditPartitionDropJob).not_to receive(:perform_later).with("audit_logs_2024")
      expect(AuditPartitionDropJob).not_to receive(:perform_later).with("audit_logs_2025")

      described_class.prune_to_year(cutoff_year)
    end
  end
end
