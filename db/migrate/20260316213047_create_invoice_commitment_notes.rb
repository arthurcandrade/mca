class CreateInvoiceCommitmentNotes < ActiveRecord::Migration[8.1]
  def change
    create_table :invoice_commitment_notes do |t|
      t.references :invoice, null: false, foreign_key: true
      t.references :commitment_note, null: false, foreign_key: true
      t.monetize :used_value

      t.timestamps
    end
    add_index :invoice_commitment_notes, [:invoice_id, :commitment_note_id], unique: true, name: "index_invoice_comm_notes_on_invoice_and_note"
  end
end
