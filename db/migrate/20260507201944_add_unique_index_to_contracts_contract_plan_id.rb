class AddUniqueIndexToContractsContractPlanId < ActiveRecord::Migration[8.1]
  disable_ddl_transaction!

  def change
    add_index :contracts, :contract_plan_id, unique: true, algorithm: :concurrently, name: "index_contracts_on_contract_plan_id_unique"
    remove_index :contracts, name: "index_contracts_on_contract_plan_id", algorithm: :concurrently
  end
end
