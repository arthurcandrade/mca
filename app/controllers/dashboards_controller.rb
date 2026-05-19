# frozen_string_literal: true

class DashboardsController < ApplicationController
  def show
    @dashboard = DashboardPresenter.new(current_user)
    authorize :dashboard, :show?
  end
end
