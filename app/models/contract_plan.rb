class ContractPlan < ApplicationRecord
  belongs_to :contracting_area
  belongs_to :contract_type, optional: true
  belongs_to :contract_status, optional: true
  belongs_to :contract_model
  belongs_to :plan_step, optional: true
  belongs_to :financial_resource_type

  enum :priority_level, { indefinido: 0, baixo: 1, medio: 2, alto: 3 }

  validates :pca_code, format: { with: /\A\d+\z/, message: "somente números" }, presence: true
  validates :pca_year, format: { with: /\A\d+\z/, message: "somente números" }, presence: true
  validates :object_name, presence: true, length: { minimum: 3, maximum: 200 }
  validates :estimated_value, numericality: { greater_than: 0 }, presence: true
  validates :description, :justification, :estimated_date, presence: true

  def title
    "#{pca_code}/#{pca_year} - #{process} - #{object_name}"
  end
end
