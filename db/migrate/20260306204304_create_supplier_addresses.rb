class CreateSupplierAddresses < ActiveRecord::Migration[8.1]
  def change
    create_table :supplier_addresses do |t|
      t.references :supplier, null: false, foreign_key: true
      t.string :postal_code
      t.string :street_address
      t.string :district
      t.string :city
      t.string :state
      t.string :complement

      t.timestamps
    end
  end
end
