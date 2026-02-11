class ChangeCommitmentNoteIdToBigintInPayments < ActiveRecord::Migration[8.1]
  def up
    change_column :payments, :commitment_note_id, :bigint
  end

  def down
    change_column :payments, :commitment_note_id, :integer
  end
end
