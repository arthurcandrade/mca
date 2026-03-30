# frozen_string_literal: true

class AuditPartitionDropJob < ApplicationJob
  queue_as :default

  def perform(table_name)
    # Ensure the table name securely matches the expected pattern
    unless table_name.match?(/^audit_logs_\d{4}$/)
      Rails.logger.error "Invalid partition table name for drop: #{table_name}"
      return
    end

    ActiveRecord::Base.connection.transaction do
      # In PostgreSQL, DETACH PARTITION makes it independent, then we DROP it.
      # This is safer and holds fewer locks on the parent table than a direct DROP.
      quoted_table = ActiveRecord::Base.connection.quote_table_name(table_name)
      ActiveRecord::Base.connection.execute("ALTER TABLE audit_logs DETACH PARTITION #{quoted_table};")
      ActiveRecord::Base.connection.execute("DROP TABLE IF EXISTS #{quoted_table};")
    end
  end
end
