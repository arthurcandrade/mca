# frozen_string_literal: true

module Audit
  class PartitionManager
    def self.create_partition_for(year)
      year_val = year.to_i
      connection = ActiveRecord::Base.connection
      table_name = connection.quote_table_name("audit_logs_#{year_val}")
      start_date = connection.quote("#{year_val}-01-01")
      end_date = connection.quote("#{year_val + 1}-01-01")

      sql = "CREATE TABLE IF NOT EXISTS #{table_name} PARTITION OF audit_logs " \
            "FOR VALUES FROM (#{start_date}) TO (#{end_date})"

      connection.execute(sql)
      Rails.logger.info("AuditLog partition for #{year_val} verified/created: audit_logs_#{year_val}")
    end

    def self.ensure_next_year_partition!
      next_year = Date.current.year + 1
      create_partition_for(next_year)
    end
  end
end
