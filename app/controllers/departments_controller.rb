class DepartmentsController < ApplicationController
  include Listable
  before_action { authorize :parameter, policy_class: ParameterPolicy }
  before_action :set_department, only: %i[ update reactivate deactivate ]

  def index
    @departments = policy_scope(Department, policy_class: ParameterPolicy)
    @departments = apply_listing_filters(@departments)
    @departments = paginate(@departments)
  end

  def create
    @department = Department.new(department_params)

    respond_to do |format|
      if @department.save
        format.turbo_stream
      else
        format.turbo_stream { render status: :unprocessable_entity }
      end
    end
  end

  def update
    respond_to do |format|
      if @department.update(department_params)
        format.turbo_stream
      else
        format.turbo_stream { render status: :unprocessable_entity }
      end
    end
  end

  def reactivate
    if @department.update(active: true)
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to parameters_path, notice: "Departamento reativado com sucesso." }
      end
    else
      redirect_to parameters_path, alert: "Erro ao reativar Departamento."
    end
  end

  def deactivate
    if @department.update(active: false)
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to parameters_path, notice: "Departamento desativado com sucesso." }
      end
    else
      redirect_to parameters_path, alert: "Erro ao desativar Departamento."
    end
  end

  private

  def set_department
    @department = Department.find(params[:id])
  end

  def department_params
    params.require(:department).permit(:name, :active)
  end
end
