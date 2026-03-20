class CreateInvoices < ActiveRecord::Migration[8.1]
  def change
    create_table :invoices do |t|
      t.references :payment, null: false, foreign_key: true
      t.integer :invoice_number
      t.date :start_date
      t.date :end_date
      t.integer :reference_month

      t.timestamps
    end
    add_index :invoices, :invoice_number, unique: true
    add_index :invoices, [:payment_id, :invoice_number], unique: true
  end
end
