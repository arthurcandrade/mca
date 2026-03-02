class AddFinancialResourceTypeToCommitmentNotes < ActiveRecord::Migration[8.1]
  def change
    add_reference :commitment_notes, :financial_resource_type, foreign_key: true
  end
end
