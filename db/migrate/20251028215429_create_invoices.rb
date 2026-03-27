class CreateInvoices < ActiveRecord::Migration[8.1]
  def change
    create_table :invoices do |t|
      t.references :payment, null: false, foreign_key: true
      t.string :identification
      t.date :start_date
      t.date :end_date
      t.integer :reference_month

      t.timestamps
    end
    add_index :invoices, :identification, unique: true
    add_index :invoices, [:payment_id, :identification], unique: true
  end
end
