# frozen_string_literal: true

class SampaController < ApplicationController
  skip_before_action :authenticate_user!
  skip_before_action :set_current_user
  skip_around_action :set_db_current_user

  def index
    render layout: false
  end

  def data
    contract_plans = load_contract_plans
    render json: contract_plans.map { |plan| serialize(plan) }
  end

  private

  def load_contract_plans
    ContractPlan.where.not(step: [ 0, 12 ])
                .includes(:department, planning_team_members: { team_member: :department })
                .order(:step, :estimated_date)
  end

  def serialize(plan)
    basic_info(plan)
      .merge(tracking_info(plan))
      .merge(sampa_status_fields(plan))
  end

  def basic_info(plan)
    {
      "ID" => plan.id,
      "Categoria/Etapa" => plan.step,
      "Status" => plan.status,
      "Tipo" => plan.contract_model,
      "Processo Administrativo" => plan.process,
      "Andamento - Objeto resumido" => plan.object_name,
      "Demanda" => plan.description,
      "Pendência" => plan.pendency_description
    }
  end

  def tracking_info(plan)
    {
      "Duração (dias)" => plan.days_since_registration,
      "Mesma Etapa" => plan.step_updated_at,
      "Mesma Etapa (dias)" => plan.days_since_last_step_update,
      "Item no Plano de Contratações" => plan.pca_code,
      "Data Prevista" => plan.estimated_date&.strftime("%d/%m/%Y"),
      "Integrantes" => plan.department_names
    }
  end

  def sampa_status_fields(plan)
    {
      "OD" => [ plan.dod_step, plan.dod_step_range ],
      "ETP" => [ plan.etp_step, plan.etp_step_range ],
      "AR" => [ plan.ar_step, plan.ar_step_range ],
      "TR" => [ plan.tr_step, plan.tr_step_range ],
      "AM" => [ plan.am_step, plan.am_step_range ]
    }
  end
end
