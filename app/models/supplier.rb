require "net/http"

class Supplier < ApplicationRecord
  has_many :contracts, dependent: :destroy

  before_validation :clean_document_identifier, if: :document_identifier_changed?

  validates :name, presence: true
  validates :document_identifier, presence: true, uniqueness: true
  validate :valid_document_identifier_api

  def formatted_document_identifier
    return if document_identifier.blank?
    document_identifier.gsub(/(\d{2})(\d{3})(\d{3})(\d{4})(\d{2})/, '\1.\2.\3/\4-\5')
  end

  private

  def clean_document_identifier
    self.document_identifier = document_identifier.gsub(/\D/, "") if document_identifier.present?
  end

  def valid_document_identifier_api
    response = Net::HTTP.get_response(URI("https://brasilapi.com.br/api/cnpj/v1/#{document_identifier}"))
    errors.add(:document_identifier, :invalid) unless response.code == "200"
  rescue
    errors.add(:document_identifier, :invalid)
  end
end
