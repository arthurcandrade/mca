class AddDescriptionToContracts < ActiveRecord::Migration[8.1]
  def change
    add_column :contracts, :description, :text
  end
end
