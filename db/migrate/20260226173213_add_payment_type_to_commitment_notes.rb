class AddPaymentTypeToCommitmentNotes < ActiveRecord::Migration[8.1]
  def change
    add_reference :commitment_notes, :payment_type, null: false, foreign_key: true
  end
end
