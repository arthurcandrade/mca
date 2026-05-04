class ReplaceFinancialResourceTypeWithEnum < ActiveRecord::Migration[8.1]
  def change
    remove_reference :commitment_notes, :financial_resource_type, foreign_key: true
    add_column :commitment_notes, :financial_resource_type, :integer

    remove_reference :contract_plans, :financial_resource_type
    add_column :contract_plans, :financial_resource_type, :integer

    drop_table :financial_resource_types do |t|
      t.string :name
      t.boolean :active, default: true

      t.timestamps
    end
  end
end
