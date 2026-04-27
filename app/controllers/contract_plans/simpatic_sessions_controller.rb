# frozen_string_literal: true

module ContractPlans
  class SimpaticSessionsController < ApplicationController
    before_action :set_contract_plan

    def create
      authorize @contract_plan, :open_in_simpatic?

      result = Simpatic::CreateSessionService.call(
        contract_plan: @contract_plan,
        user: current_user
      )

      if result.success?
        render json: { url: result.value[:url] }, status: :ok
      else
        render json: { error: result.error }, status: :unprocessable_content
      end
    end

    private

    def set_contract_plan
      @contract_plan = ContractPlan.find(params[:contract_plan_id])
    end
  end
end
