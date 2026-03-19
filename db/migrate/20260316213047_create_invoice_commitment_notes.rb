class CreateInvoiceCommitmentNotes < ActiveRecord::Migration[8.1]
  def change
    create_table :invoice_commitment_notes do |t|
      t.references :invoice, null: false, foreign_key: true
      t.references :commitment_note, null: false, foreign_key: true
      t.monetize :used_value

      t.timestamps
    end
  end
end
