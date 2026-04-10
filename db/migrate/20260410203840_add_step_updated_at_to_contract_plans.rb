class AddStepUpdatedAtToContractPlans < ActiveRecord::Migration[8.1]
  def change
    add_column :contract_plans, :step_updated_at, :datetime
  end
end
