# frozen_string_literal: true

class SupplierContact < ApplicationRecord
  belongs_to :supplier

  validates :name, presence: true
  validates :position, presence: true
  validates :phone_number, presence: true
  validates :email_address, presence: true
end
