class ContractingAreasController < ApplicationController
  before_action :set_contracting_area, only: %i[ update reactivate deactivate ]

  def create
    @contracting_area = ContractingArea.new(contracting_area_params)

    respond_to do |format|
      if @contracting_area.save
        format.turbo_stream
      else
        format.turbo_stream { render status: :unprocessable_entity }
      end
    end
  end

  def update
    respond_to do |format|
      if @contracting_area.update(contracting_area_params)
        format.turbo_stream
      else
        format.turbo_stream { render status: :unprocessable_entity }
      end
    end
  end

  def reactivate
    if @contracting_area.update(active: true)
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to parameters_path, notice: "Departamento reativado com sucesso." }
      end
    else
      redirect_to parameters_path, alert: "Erro ao reativar Departamento."
    end
  end

  def deactivate
    if @contracting_area.update(active: false)
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to parameters_path, notice: "Departamento desativado com sucesso." }
      end
    else
      redirect_to parameters_path, alert: "Erro ao desativar Departamento."
    end
  end

  private

  def set_contracting_area
    @contracting_area = ContractingArea.find(params[:id])
  end

  def contracting_area_params
    params.require(:contracting_area).permit(:name, :active)
  end
end
