# frozen_string_literal: true

class ParametersController < ApplicationController
  include Listable

  before_action :set_model, unless: -> { controller_name == "parameters" }
  before_action :set_record, only: %i[edit update toggle_active], unless: -> { controller_name == "parameters" }
  before_action { authorize :parameter, policy_class: ParameterPolicy }

  def index
    if controller_name == "parameters"
      index_all_parameters
    else
      index_specific_parameter
    end
  end

  def new
    @record = @model_class.new
    instance_variable_set("@#{@model_name}", @record)
  end

  def edit
    instance_variable_set("@#{@model_name}", @record)
  end

  def create
    @record = @model_class.new(parameter_params)
    instance_variable_set("@#{@model_name}", @record)

    respond_to do |format|
      if @record.save
        @records = @model_class.active.order(:name)
        format.turbo_stream
      else
        format.turbo_stream { render :create, status: :unprocessable_content }
      end
    end
  end

  def update
    respond_to do |format|
      if @record.update(parameter_params)
        @records = @model_class.active.order(:name)
        format.turbo_stream
      else
        format.turbo_stream { render :update, status: :unprocessable_content }
      end
    end
  end

  def toggle_active
    @record.update!(active: !@record.active)
    respond_with_turbo_stream
  end

  private

  def index_all_parameters
    @departments = Department.order(:name)
    @contract_types = ContractType.order(:name)
    @contract_management_roles = ContractManagementRole.order(:name)
    @job_titles = JobTitle.order(:name)
    @financial_resource_types = FinancialResourceType.order(:name)
  end

  def index_specific_parameter
    @records = paginate(apply_listing_filters(policy_scope(@model_class)))
    instance_variable_set("@#{controller_name}", @records)
  end

  def respond_with_turbo_stream
    @records = @model_class.active.order(:name)
    @inactive_records = @model_class.inactive.order(:name)
    respond_to do |format|
      format.turbo_stream { render :toggle_active }
      format.html { redirect_to_parameters_with_notice }
    end
  end

  def redirect_to_parameters_with_notice
    status_pt = @record.active? ? "ativado" : "desativado"
    prefix = @model_class == FinancialResourceType ? "Tipo de Recurso Financeiro" : @model_class.model_name.human
    redirect_to parameters_path, notice: "#{prefix} #{status_pt} com sucesso."
  end

  def set_model
    @model_class = controller_name.classify.constantize
    @model_name = controller_name.singularize
  end

  def set_record
    @record = @model_class.find(params[:id])
  end

  def parameter_params
    params.expect(@model_name.to_sym => %i[name active])
  end
end
