class CreateCommitmentNotes < ActiveRecord::Migration[8.1]
  def change
    create_table :commitment_notes do |t|
      t.references :payment, null: false, foreign_key: true
      t.string :source_number
      t.string :action_identifier
      t.string :document_number
      t.string :reference
      t.string :compressed_allocation
      t.decimal :commited_value, precision: 14, scale: 2
      t.string :expense_nature

      t.timestamps
    end
  end
end
