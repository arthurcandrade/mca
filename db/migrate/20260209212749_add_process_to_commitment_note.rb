class AddProcessToCommitmentNote < ActiveRecord::Migration[8.1]
  def change
    add_column :commitment_notes, :process, :string
  end
end
