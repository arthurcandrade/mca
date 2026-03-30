# frozen_string_literal: true

class SupplierContact < ApplicationRecord
  belongs_to :supplier

  validates :name, presence: true
  validates :position, presence: true
  validates :phone_number, presence: true
  validates :email_address, presence: true

  scope :search, lambda { |query|
    where("name ILIKE :q OR position ILIKE :q OR email_address ILIKE :q", q: "%#{sanitize_sql_like(query)}%")
  }
end
