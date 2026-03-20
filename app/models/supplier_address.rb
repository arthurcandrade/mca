# frozen_string_literal: true

class SupplierAddress < ApplicationRecord
  belongs_to :supplier

  before_validation :clean_postal_code, if: :postal_code_changed?

  validates :postal_code, presence: true, format: { with: /\A\d{8}\z/, message: :invalid }
  validates :street_address, :district, :city, :state, presence: true, length: { in: 2..100 }
  validates :complement, length: { maximum: 100 }, allow_blank: true

  def formatted_postal_code
    return if postal_code.blank?

    postal_code.gsub(/(\d{5})(\d{3})/, '\1-\2')
  end

  private

  def clean_postal_code
    self.postal_code = postal_code.gsub(/\D/, "") if postal_code.present?
  end
end
