# frozen_string_literal: true

module Audit
  class PartitionManager
    def self.create_partition_for(year)
      table_name = "audit_logs_#{year}"
      start_date = "#{year}-01-01"
      end_date = "#{year + 1}-01-01"

      sql = <<-SQL.squish
        CREATE TABLE IF NOT EXISTS #{table_name} PARTITION OF audit_logs
        FOR VALUES FROM ('#{start_date}') TO ('#{end_date}');
      SQL

      ActiveRecord::Base.connection.execute(sql)
      Rails.logger.info("AuditLog partition for #{year} verified/created: #{table_name}")
    end

    def self.ensure_next_year_partition!
      next_year = Date.current.year + 1
      create_partition_for(next_year)
    end
  end
end
