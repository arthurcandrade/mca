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
      allow(AuditPartitionDropJob).to receive(:perform_later)

      described_class.prune_to_year(cutoff_year)

      expect(AuditPartitionDropJob).to have_received(:perform_later).with("audit_logs_2023")
      expect(AuditPartitionDropJob).not_to have_received(:perform_later).with("audit_logs_2024")
      expect(AuditPartitionDropJob).not_to have_received(:perform_later).with("audit_logs_2025")
    end
  end
end
