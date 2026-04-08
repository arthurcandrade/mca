# frozen_string_literal: true

module Audit
  class PartitionManager
    def self.create_partition_for(year)
      quoted = partition_quotes(year)
      sql = <<-SQL.squish
        CREATE TABLE IF NOT EXISTS #{quoted[:table]} PARTITION OF audit_logs
        FOR VALUES FROM (#{quoted[:start]}) TO (#{quoted[:end]});
      SQL

      ActiveRecord::Base.connection.execute(sql)
      Rails.logger.info("AuditLog partition for #{year} verified/created: audit_logs_#{year}")
    end

    def self.partition_quotes(year)
      {
        table: ActiveRecord::Base.connection.quote_table_name("audit_logs_#{year}"),
        start: ActiveRecord::Base.connection.quote("#{year}-01-01"),
        end: ActiveRecord::Base.connection.quote("#{year + 1}-01-01")
      }
    end

    def self.ensure_next_year_partition!
      next_year = Date.current.year + 1
      create_partition_for(next_year)
    end
  end
end
