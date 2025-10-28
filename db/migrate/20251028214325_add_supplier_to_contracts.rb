class AddSupplierToContracts < ActiveRecord::Migration[8.1]
  def change
    add_reference :contracts, :supplier, null: false, foreign_key: true
  end
end
