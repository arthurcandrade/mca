# frozen_string_literal: true

Rails.application.config.after_initialize do
  # Check if we are running a Web Server (Puma) or a Background Worker (SolidQueue)
  # This prevents the DB from being queried during simple commands like `rails assets:precompile` or `rails db:migrate`
  if defined?(Rails::Server) || defined?(SolidQueue::Worker) || defined?(SolidQueue::Supervisor)
    Thread.new do
      sleep 5 # Wait 5 seconds to guarantee ActiveRecord connection pool is warm

      begin
        Audit::PartitionManager.ensure_next_year_partition!
      rescue StandardError => e
        Rails.logger.error("[Audit Partition Boot] Failed to verify system partitions: #{e.message}")
      end
    end
  end
end
