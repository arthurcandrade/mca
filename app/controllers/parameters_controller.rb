# frozen_string_literal: true

class ParametersController < ApplicationController
  include Listable
  before_action :set_model, unless: -> { controller_name == "parameters" }
  before_action :set_record, only: %i[edit update toggle_active], unless: -> { controller_name == "parameters" }
  before_action { authorize :parameter, policy_class: ParameterPolicy }

  def index
    if controller_name == "parameters"
      @departments = Department.order(:name)
      @contract_types = ContractType.order(:name)
      @contract_management_roles = ContractManagementRole.order(:name)
      @job_titles = JobTitle.order(:name)
      @financial_resource_types = FinancialResourceType.order(:name)
    else
      @records = policy_scope(@model_class)
      @records = apply_listing_filters(@records)
      @records = paginate(@records)
      instance_variable_set("@#{controller_name}", @records)
    end
  end

  def new
    @record = @model_class.new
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
        format.turbo_stream { render :create, status: :unprocessable_entity }
      end
    end
  end

  def edit
    instance_variable_set("@#{@model_name}", @record)
  end

  def update
    respond_to do |format|
      if @record.update(parameter_params)
        @records = @model_class.active.order(:name)
        format.turbo_stream
      else
        format.turbo_stream { render :update, status: :unprocessable_entity }
      end
    end
  end

  def toggle_active
    @record.update!(active: !@record.active)
    respond_with_turbo_stream
  end

  private

  def respond_with_turbo_stream
    @records = @model_class.active.order(:name)
    @inactive_records = @model_class.inactive.order(:name)
    respond_to do |format|
      format.turbo_stream { render :toggle_active }
      format.html do
        status_pt = @record.active? ? "ativado" : "desativado"
        model_name_pt = @model_class == FinancialResourceType ? "Tipo de Recurso Financeiro" : @model_class.model_name.human
        redirect_to parameters_path, notice: "#{model_name_pt} #{status_pt} com sucesso."
      end
    end
  end

  def set_model
    @model_class = controller_name.classify.constantize
    @model_name = controller_name.singularize
  end

  def set_record
    @record = @model_class.find(params[:id])
  end

  def parameter_params
    params.require(@model_name.to_sym).permit(:name, :active)
  end
end
