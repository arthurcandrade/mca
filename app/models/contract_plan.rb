# frozen_string_literal: true

class ContractPlan < ApplicationRecord
  belongs_to :department
  belongs_to :contract_type, optional: true

  belongs_to :financial_resource_type

  has_many :planning_team_members, lambda {
    order(:plan_role, :team_member_id)
  }, dependent: :destroy, inverse_of: :contract_plan
  accepts_nested_attributes_for :planning_team_members, allow_destroy: true, reject_if: :all_blank

  has_many :contracts, dependent: :restrict_with_error

  enum :priority_level, { indefinido: 0, baixo: 1, medio: 2, alto: 3 }
  enum :status, { indefinido: 0, andamento: 1, sobrestado: 2, gestao: 3, arquivo: 4 }, prefix: true
  enum :contract_model, { indefinido: 0, contratacao: 1, prorrogacao: 2 }, prefix: true
  enum :step, {
    indefinido: 0,
    planejamento_diligencia: 1,
    apuracao_indice_reajuste: 2,
    atesto_conveniencia_oportunidade: 3,
    orcamento_mapa_estimativo: 4,
    relatorio_contratacao: 5,
    disponibilidade_orcamentaria: 6,
    minuta_edital: 7,
    parecer_autorizacao: 8,
    selecao_fornecedor: 9,
    emissao_empenho: 10,
    assinatura_contrato: 11
  }, prefix: true

  scope :search, lambda { |query|
    return all if query.blank?

    where(
      "contract_plans.pca_code ILIKE :query OR contract_plans.pca_year ILIKE :query OR " \
      "contract_plans.process ILIKE :query OR contract_plans.object_name ILIKE :query",
      query: "%#{query}%"
    )
  }

  validates :pca_code, format: { with: /\A\d+\z/, message: :invalid }, presence: true, length: { maximum: 4 }
  validates :pca_year, format: { with: /\A\d+\z/, message: :invalid }, presence: true, length: { maximum: 4 }
  validates :process, presence: true, length: { maximum: 16 }
  validates :object_name, presence: true, length: { maximum: 128 }
  validates :description, presence: true, length: { maximum: 1024 }
  validates :justification, presence: true, length: { maximum: 1024 }
  validates :estimated_date, presence: true
  validates :pendency_description, length: { maximum: 128 }
  validates :local_description, length: { maximum: 128 }

  monetize :estimated_value_cents

  validates :estimated_value, numericality: { greater_than: 0 }, presence: true
  validates :priority_level, :description, :justification, :estimated_date, presence: true

  def title
    "#{pca_code}/#{pca_year} - #{process} - #{object_name}"
  end
end
