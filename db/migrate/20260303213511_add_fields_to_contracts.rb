class AddFieldsToContracts < ActiveRecord::Migration[8.1]
  def up
    add_reference :contracts, :contract_plan, null: true, foreign_key: true
    add_column :contracts, :additive_term_type, :integer

    # Safely swap String to Integer Default Enum
    remove_column :contracts, :contract_type
    add_column :contracts, :contract_type, :integer, default: 1
  end

  def down
    remove_reference :contracts, :contract_plan
    remove_column :contracts, :additive_term_type

    remove_column :contracts, :contract_type
    add_column :contracts, :contract_type, :string
  end
end
