# frozen_string_literal: true

class AuditLog < ApplicationRecord
  self.primary_key = :id # Specify composite key or id for Rails to understand

  # AuditLog is immutable from the application side
  def readonly?
    !new_record?
  end

  # Custom getter since table holds raw db table names (e.g., 'users') instead of ruby classes ('User')
  def item
    return nil if item_type.blank? || item_id.blank?

    item_type.classify.safe_constantize&.find_by(id: item_id)
  end

  # Associations if needed, but since item_id is varchar we don't strictly define belongs_to without custom logic
  # Optional:
  # belongs_to :user, class_name: 'User', foreign_key: -> { Arel.sql("metadata->>'user_id'") }, optional: true

  # Scopes for filtering via JSONB and standard columns
  scope :by_item_type, ->(type) { where(item_type: type) if type.present? }
  scope :by_event, ->(event) { where(event: event) if event.present? }
  scope :by_user_id, ->(user_id) { where("metadata->>'user_id' = ?", user_id.to_s) if user_id.present? }
  scope :created_between, lambda { |start_date, end_date|
    if start_date.present? && end_date.present?
      where(created_at: start_date.beginning_of_day..end_date.end_of_day)
    elsif start_date.present?
      where(created_at: start_date.beginning_of_day..)
    elsif end_date.present?
      where(created_at: ..end_date.end_of_day)
    end
  }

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

  def user
    user_id = metadata["user_id"]
    return nil if user_id.blank?

    User.find_by(id: user_id)
  end

  def parent_resources
    klass = item_type.classify.safe_constantize
    return nil unless klass

    data = object_after.presence || object_before.presence || {}
    klass.reflect_on_all_associations(:belongs_to).filter_map do |reflection|
      find_parent_from_data(reflection, data)
    end
  end

  private

  def find_parent_from_data(reflection, data)
    fk = reflection.foreign_key
    return nil if data[fk].blank?

    parent_class = begin
      reflection.klass
    rescue StandardError
      nil
    end
    parent_class&.find_by(id: data[fk])
  end
end
