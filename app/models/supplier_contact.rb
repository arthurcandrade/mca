# frozen_string_literal: true

class SupplierContact < ApplicationRecord
  belongs_to :supplier

  validates :name, presence: true, length: { maximum: 100 }
  validates :position, presence: true, length: { maximum: 100 }
  validates :phone_number, presence: true, length: { maximum: 20 }, format: { with: /\A\+?\d+(?:[\s.-]\d+)*\z/ }
  validates :email_address, presence: true, length: { maximum: 100 }, format: { with: URI::MailTo::EMAIL_REGEXP }

  scope :search, lambda { |query|
    where("name ILIKE :q OR position ILIKE :q OR email_address ILIKE :q", q: "%#{sanitize_sql_like(query)}%")
  }
end
