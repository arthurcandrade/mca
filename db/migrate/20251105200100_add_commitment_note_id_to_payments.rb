class AddCommitmentNoteIdToPayments < ActiveRecord::Migration[8.1]
  def change
    add_column :payments, :commitment_note_id, :integer
  end
end
