class PlanStepsController < ApplicationController
  before_action :set_plan_step, only: [ :update ]

  def create
    @plan_step = PlanStep.new(plan_step_params)
    if @plan_step.save
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to parameters_path, notice: "Etapa de Planejamento criada com sucesso." }
      end
    else
      render turbo_stream: turbo_stream.replace("plan_step_form", partial: "parameters/form", locals: { record: @plan_step, custom_id: "plan_step" })
    end
  end

  def update
    if @plan_step.update(plan_step_params)
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to parameters_path, notice: "Etapa de Planejamento atualizada com sucesso." }
      end
    else
      render turbo_stream: turbo_stream.replace("plan_step_form_#{@plan_step.id}", partial: "parameters/form", locals: { record: @plan_step, custom_id: "plan_step_#{@plan_step.id}" })
    end
  end

  private

  def set_plan_step
    @plan_step = PlanStep.find(params[:id])
  end

  def plan_step_params
    params.require(:plan_step).permit(:name, :active)
  end
end
