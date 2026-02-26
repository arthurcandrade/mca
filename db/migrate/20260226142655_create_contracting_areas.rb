class CreateContractingAreas < ActiveRecord::Migration[8.1]
  def change
    create_table :contracting_areas do |t|
      t.string :name
      t.boolean :active, default: true

      t.timestamps
    end
  end
end
