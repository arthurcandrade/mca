# frozen_string_literal: true

require "rails_helper"

RSpec.describe Audit::PartitionManager do
  # Cleanup partitions created by the tests to avoid polluting the dev/test schema permenantly
  # rubocop:disable RSpec/BeforeAfterAll
  after(:all) do
    connection = ActiveRecord::Base.connection
    next_year = Date.current.year + 1
    connection.execute("DROP TABLE IF EXISTS audit_logs_2030;")
    connection.execute("DROP TABLE IF EXISTS audit_logs_#{next_year};")
  end
  # rubocop:enable RSpec/BeforeAfterAll

  describe ".create_partition_for" do
    it "creates a new partition for the specified year natively in PostgreSQL" do
      # Test executing for year 2030
      expect do
        described_class.create_partition_for(2030)
      end.not_to raise_error

      # Verify it actually exists in the db schema
      connection = ActiveRecord::Base.connection
      expect(connection.table_exists?("audit_logs_2030")).to be true
    end
  end

  describe ".ensure_next_year_partition!" do
    it "creates a partition for Date.current.year + 1" do
      next_year = Date.current.year + 1

      expect do
        described_class.ensure_next_year_partition!
      end.not_to raise_error

      connection = ActiveRecord::Base.connection
      expect(connection.table_exists?("audit_logs_#{next_year}")).to be true
    end
  end
end
