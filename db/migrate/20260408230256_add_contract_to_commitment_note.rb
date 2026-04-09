class AddContractToCommitmentNote < ActiveRecord::Migration[8.1]
  def change
    add_reference :commitment_notes, :contract, foreign_key: true
  end
end
