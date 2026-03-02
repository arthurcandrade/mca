class ContractingAreasController < ApplicationController
  before_action :set_contracting_area, only: [ :update, :reactivate ]

  def create
    @contracting_area = ContractingArea.new(contracting_area_params)
    if @contracting_area.save
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to parameters_path, notice: "Departamento criado com sucesso." }
      end
    else
      render turbo_stream: turbo_stream.replace("contracting_area_form", partial: "parameters/form", locals: { record: @contracting_area, custom_id: "contracting_area" })
    end
  end

  def update
    if @contracting_area.update(contracting_area_params)
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to parameters_path, notice: "Departamento atualizado com sucesso." }
      end
    else
      render turbo_stream: turbo_stream.replace("contracting_area_form_#{@contracting_area.id}", partial: "parameters/form", locals: { record: @contracting_area, custom_id: "contracting_area_#{@contracting_area.id}" })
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

  private

  def set_contracting_area
    @contracting_area = ContractingArea.find(params[:id])
  end

  def contracting_area_params
    params.require(:contracting_area).permit(:name, :active)
  end
end
