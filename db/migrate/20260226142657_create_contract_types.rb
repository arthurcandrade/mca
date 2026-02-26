class CreateContractTypes < ActiveRecord::Migration[8.1]
  def change
    create_table :contract_types do |t|
      t.string :name
      t.boolean :active, default: true

      t.timestamps
    end
  end
end
