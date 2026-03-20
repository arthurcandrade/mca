class CreateCommitmentNotes < ActiveRecord::Migration[8.1]
  def change
    create_table :commitment_notes do |t|
      t.references :payment, null: false, foreign_key: true
      t.string :source_number
      t.string :action_identifier
      t.string :document_number
      t.string :reference
      t.string :compressed_allocation
      t.monetize :commited_value
      t.string :expense_nature

      t.timestamps
    end
    add_index :commitment_notes, :document_number, unique: true
  end
end
