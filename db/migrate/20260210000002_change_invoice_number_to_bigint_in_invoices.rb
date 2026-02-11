class ChangeInvoiceNumberToBigintInInvoices < ActiveRecord::Migration[8.1]
  def up
    change_column :invoices, :invoice_number, :bigint
  end

  def down
    change_column :invoices, :invoice_number, :integer
  end
end
