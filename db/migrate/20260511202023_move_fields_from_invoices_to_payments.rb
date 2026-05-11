class MoveFieldsFromInvoicesToPayments < ActiveRecord::Migration[8.1]
  def change
    remove_column :invoices, :start_date, :date
    remove_column :invoices, :end_date, :date
    remove_column :invoices, :reference_month, :integer

    add_column :payments, :start_date, :date
    add_column :payments, :end_date, :date
    add_column :payments, :reference_month, :integer
    add_column :payments, :process, :string
    add_column :payments, :dispatch, :string
    add_column :payments, :notice_date, :date
  end
end
