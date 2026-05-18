# frozen_string_literal: true

class ContractPlan < ApplicationRecord
  belongs_to :department
  belongs_to :contract_type, optional: true

  has_many :planning_team_members, lambda {
    order(:plan_role, :team_member_id)
  }, dependent: :destroy, inverse_of: :contract_plan
  accepts_nested_attributes_for :planning_team_members, allow_destroy: true, reject_if: :all_blank

  has_many :contracts, dependent: :restrict_with_error

  enum :financial_resource_type, { custeio: 1, investimento: 2 }
  enum :priority_level, { indefinido: 0, baixo: 1, medio: 2, alto: 3 }
  enum :status, { indefinido: 0, andamento: 1, sobrestado: 2, gestao: 3, arquivo: 4 }, prefix: true
  enum :contract_model, { indefinido: 0, contratacao: 1, prorrogacao: 2, aditivo: 3, outro: 4 }, prefix: true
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
    assinatura_contrato: 11,
    gestao_arquivo: 12
  }, prefix: true

  before_save :set_step_updated_at, if: :should_update_step_timestamp?

  attribute :dod_step, :integer, default: 0
  attribute :dod_step_range, :integer, default: 3
  attribute :etp_step, :integer, default: 0
  attribute :etp_step_range, :integer, default: 13
  attribute :ar_step, :integer, default: 0
  attribute :ar_step_range, :integer, default: 7
  attribute :tr_step, :integer, default: 0
  attribute :tr_step_range, :integer, default: 2
  attribute :am_step, :integer, default: 0
  attribute :am_step_range, :integer, default: 3

  scope :by_department, ->(department_id) { where(department_id: department_id) }
  scope :available, lambda { |current_contract_id = nil|
    left_outer_joins(:contracts).where(contracts: { id: [ nil, current_contract_id ] })
  }

  scope :search, lambda { |query|
    return all if query.blank?

    where(
      "contract_plans.pca_code ILIKE :query OR contract_plans.pca_year ILIKE :query OR " \
      "contract_plans.process ILIKE :query OR contract_plans.object_name ILIKE :query",
      query: "%#{query}%"
    )
  }

  validates :pca_code, format: { with: /\A\d+\z/, message: :invalid }, presence: true, length: { maximum: 4 },
                       uniqueness: { scope: :pca_year, message: :taken }
  validates :pca_year, format: { with: /\A\d+\z/, message: :invalid }, presence: true, length: { maximum: 4 }
  validates :process, format: { with: /\A\d+\z/ }, length: { maximum: 16 }, allow_blank: true
  validates :object_name, presence: true, length: { maximum: 50 }
  validates :description, presence: true, length: { maximum: 100 }
  validates :justification, presence: true, length: { maximum: 500 }
  validates :estimated_date, presence: true
  validates :pendency_description, length: { maximum: 128 }
  validates :local_description, length: { maximum: 128 }

  monetize :estimated_value_cents

  validates :estimated_value, numericality: { greater_than: 0 }, presence: true
  validates :priority_level, presence: true
  validates :loa_reference, presence: true, length: { maximum: 64 }

  validates :dod_step, :dod_step_range, :etp_step, :etp_step_range, :ar_step, :ar_step_range, :tr_step, :tr_step_range,
            :am_step, :am_step_range, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :dod_step, comparison: { less_than_or_equal_to: :dod_step_range, allow_nil: true }
  validates :etp_step, comparison: { less_than_or_equal_to: :etp_step_range, allow_nil: true }
  validates :ar_step, comparison: { less_than_or_equal_to: :ar_step_range, allow_nil: true }
  validates :tr_step, comparison: { less_than_or_equal_to: :tr_step_range, allow_nil: true }
  validates :am_step, comparison: { less_than_or_equal_to: :am_step_range, allow_nil: true }

  def title
    "#{pca_code}/#{pca_year} - #{process} - #{object_name}"
  end

  def departments
    Department.where(id: planning_team_members.joins(:team_member).select("team_members.department_id")).distinct
  end

  def department_names
    departments.pluck(:name)
  end

  def days_since_registration
    return 0 unless registration_date

    (Date.current - registration_date.to_date).to_i
  end

  def days_since_last_step_update
    return 0 unless step_updated_at

    (Date.current - step_updated_at.to_date).to_i
  end

  private

  def set_step_updated_at
    self.step_updated_at = Time.current
  end

  def should_update_step_timestamp?
    will_save_change_to_step? || (new_record? && step_updated_at.nil?)
  end
end
