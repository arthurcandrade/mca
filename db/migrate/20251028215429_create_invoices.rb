class CreateInvoices < ActiveRecord::Migration[8.1]
  def change
    create_table :invoices do |t|
      t.references :payment, null: false, foreign_key: true
      t.integer :invoice_number
      t.date :start_date
      t.date :end_date
      t.decimal :paid_value

      t.timestamps
    end
  end
end
