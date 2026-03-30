# frozen_string_literal: true

require "rails_helper"

RSpec.describe AuditPartitionDropJob, type: :job do
  let(:table_name) { "audit_logs_2040" }
  let(:connection) { ActiveRecord::Base.connection }

  before do
    # Create the partition manually to test dropping it
    connection.execute("CREATE TABLE IF NOT EXISTS #{table_name} PARTITION OF audit_logs FOR VALUES FROM ('2040-01-01') TO ('2041-01-01')")
  end

  after do
    # Cleanup in case the job failed
    connection.execute("DROP TABLE IF EXISTS #{table_name}")
  end

  describe "#perform" do
    it "detaches and drops the partition when table_name is valid" do
      expect(connection.table_exists?(table_name)).to be true

      expect do
        described_class.new.perform(table_name)
      end.not_to raise_error

      expect(connection.table_exists?(table_name)).to be false
    end

    it "skips execution and logs error when table_name is invalid" do
      invalid_table = "users; DROP TABLE users; --"

      allow(Rails.logger).to receive(:error)

      expect do
        described_class.new.perform(invalid_table)
      end.not_to raise_error

      expect(Rails.logger).to have_received(:error).with(/Invalid partition table name/)
    end

    it "skips execution when table_name does not match pattern" do
      invalid_table = "other_table"

      allow(Rails.logger).to receive(:error)

      described_class.new.perform(invalid_table)

      expect(Rails.logger).to have_received(:error).with(/Invalid partition table name/)
    end
  end
end
