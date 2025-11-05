class RemovePaymentIdFromCommitmentNotes < ActiveRecord::Migration[8.1]
  def change
    remove_column :commitment_notes, :payment_id, :integer
  end
end
