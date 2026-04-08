# frozen_string_literal: true

class AddFieldsToContractPlans < ActiveRecord::Migration[8.1]
  def change
    add_column :contract_plans, :loa_reference, :string, limit: 64
    add_column :contract_plans, :dod_step, :integer
    add_column :contract_plans, :dod_step_range, :integer
    add_column :contract_plans, :etp_step, :integer
    add_column :contract_plans, :etp_step_range, :integer
    add_column :contract_plans, :ar_step, :integer
    add_column :contract_plans, :ar_step_range, :integer
    add_column :contract_plans, :tr_step, :integer
    add_column :contract_plans, :tr_step_range, :integer
    add_column :contract_plans, :am_step, :integer
    add_column :contract_plans, :am_step_range, :integer
  end
end
