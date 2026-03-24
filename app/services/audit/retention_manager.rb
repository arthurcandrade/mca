# frozen_string_literal: true

module Audit
  class RetentionManager
    def self.prune_to_year(cutoff_year)
      # Identify partitions older than cutoff_year
      # Our partitions are named audit_logs_YYYY
      tables = ActiveRecord::Base.connection.tables.grep(/^audit_logs_\d{4}$/)

      tables.each do |table_name|
        year = table_name.split("_").last.to_i
        if year < cutoff_year.to_i
          # Delegate to a background job to drop/detach partition via Solid Queue
          AuditPartitionDropJob.perform_later(table_name)
        end
      end
    end
  end
end
