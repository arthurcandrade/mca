class CreateSuppliers < ActiveRecord::Migration[8.1]
  def change
    create_table :suppliers do |t|
      t.string :name
      t.string :trade
      t.string :document_identifier

      t.timestamps
    end
    add_index :suppliers, :document_identifier, unique: true
  end
end
