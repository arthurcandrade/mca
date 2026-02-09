class CreateSupplierContacts < ActiveRecord::Migration[8.1]
  def change
    create_table :supplier_contacts do |t|
      t.references :supplier, null: false, foreign_key: true
      t.string :name
      t.string :position
      t.string :phone_number
      t.string :email_address

      t.timestamps
    end
    add_index :supplier_contacts, :email_address
  end
end
