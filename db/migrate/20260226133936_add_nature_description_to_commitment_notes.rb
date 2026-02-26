class AddNatureDescriptionToCommitmentNotes < ActiveRecord::Migration[8.1]
  def change
    add_column :commitment_notes, :nature_description, :string
  end
end
