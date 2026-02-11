class AddReferenceMonthToInvoices < ActiveRecord::Migration[8.1]
  def change
    add_column :invoices, :reference_month, :string
  end
end
