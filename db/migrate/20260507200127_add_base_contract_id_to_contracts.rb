class AddBaseContractIdToContracts < ActiveRecord::Migration[8.1]
  disable_ddl_transaction!

  def change
    add_reference :contracts, :base_contract, null: true, foreign_key: { to_table: :contracts }, index: { algorithm: :concurrently }
  end
end
