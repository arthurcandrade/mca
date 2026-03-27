# frozen_string_literal: true

class Supplier < ApplicationRecord
  has_many :contracts, dependent: :destroy
  has_many :supplier_contacts, dependent: :destroy
  has_one :supplier_address, dependent: :destroy

  scope :active, lambda {
    where("EXISTS (?)", Contract.in_execution.where("contracts.supplier_id = suppliers.id").select(1))
  }

  scope :inactive, lambda {
    where("NOT EXISTS (?)", Contract.in_execution.where("contracts.supplier_id = suppliers.id").select(1))
  }

  scope :search, lambda { |query|
    return all if query.blank?

    where("name ILIKE :q OR document_identifier ILIKE :q", q: "%#{query}%")
  }

  accepts_nested_attributes_for :supplier_address, update_only: true, reject_if: :all_blank

  before_validation :clean_document_identifier, if: :document_identifier_changed?

  validates :name, presence: true, length: { maximum: 255 }
  validates :trade, length: { maximum: 255 }
  validates :document_identifier, presence: true, uniqueness: true, format: { with: /\A\d{14}\z/, message: :invalid }

  def formatted_document_identifier
    return if document_identifier.blank?

    document_identifier.gsub(/(\d{2})(\d{3})(\d{3})(\d{4})(\d{2})/, '\1.\2.\3/\4-\5')
  end

  private

  def clean_document_identifier
    self.document_identifier = document_identifier.gsub(/\D/, "") if document_identifier.present?
  end
end
