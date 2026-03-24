# frozen_string_literal: true

namespace :audit do
  desc "Ensure the audit logs partition for the next year exists"
  task ensure_partitions: :environment do
    Audit::PartitionManager.ensure_next_year_partition!
  end
end
