# frozen_string_literal: true

module Audit
  class PartitionManager
    def self.create_partition_for(year)
      table_name = "audit_logs_#{year}"
      start_date = "#{year}-01-01"
      end_date = "#{year + 1}-01-01"

      quoted_table = ActiveRecord::Base.connection.quote_table_name(table_name)
      quoted_start = ActiveRecord::Base.connection.quote(start_date)
      quoted_end = ActiveRecord::Base.connection.quote(end_date)

      sql = <<-SQL.squish
        CREATE TABLE IF NOT EXISTS #{quoted_table} PARTITION OF audit_logs
        FOR VALUES FROM (#{quoted_start}) TO (#{quoted_end});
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
