# frozen_string_literal: true

class ApplicationRecord < ActiveRecord::Base
  primary_abstract_class

  has_many :audit_logs, lambda { |record|
    unscope(where: :item_type).where(item_type: record.class.table_name)
  }, as: :item, class_name: "AuditLog", dependent: nil, inverse_of: false
end
