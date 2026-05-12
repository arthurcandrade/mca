class AddDueDateAndStatusToInvoices < ActiveRecord::Migration[8.1]
  def change
    add_column :invoices, :due_date, :date
    add_column :invoices, :status, :integer, default: 1
  end
end
