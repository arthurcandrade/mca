# frozen_string_literal: true

class ApplicationRecord < ActiveRecord::Base
  primary_abstract_class

  # rubocop:disable Rails/HasManyOrHasOneDependent, Rails/InverseOf
  has_many :audit_logs, lambda { |record|
    unscope(where: :item_type).where(item_type: record.class.table_name)
  }, as: :item, class_name: "AuditLog"
  # rubocop:enable Rails/HasManyOrHasOneDependent, Rails/InverseOf
end
