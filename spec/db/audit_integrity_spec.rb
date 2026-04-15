# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Database Audit Integrity", type: :model do
  it "ensures every application table has the audit trigger attached" do
    unaudited_tables = find_unaudited_tables
    expect(unaudited_tables).to be_empty, failure_message(unaudited_tables)
  end

  private

  def find_unaudited_tables
    triggers_by_table = audit_triggers_by_table
    application_tables.reject do |table|
      expected_trigger = "audit_trigger_#{table}"
      triggers_by_table[table]&.include?(expected_trigger)
    end
  end

  def application_tables
    connection = ActiveRecord::Base.connection
    excluded_prefixes = %w[schema_ ar_internal_ audit_logs solid_ queue_]

    connection.tables.reject do |table|
      excluded_prefixes.any? { |prefix| table.start_with?(prefix) }
    end
  end

  def audit_triggers_by_table
    connection = ActiveRecord::Base.connection
    triggers = connection.select_all(<<~SQL.squish)
      SELECT event_object_table AS table_name, trigger_name
      FROM information_schema.triggers
      WHERE trigger_name LIKE 'audit_trigger_%'
    SQL

    triggers.each_with_object({}) do |row, hash|
      hash[row["table_name"]] ||= []
      hash[row["table_name"]] << row["trigger_name"]
    end
  end

  def failure_message(tables)
    "The following tables are missing the audit trigger: #{tables.join(', ')}. " \
      "Please create a migration using `add_audit_trigger(:table_name)`."
  end
end
