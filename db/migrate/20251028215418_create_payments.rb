class CreatePayments < ActiveRecord::Migration[8.1]
  def change
    create_table :payments do |t|
      t.references :contract, null: false, foreign_key: true
      t.string :description, limit: 100

      t.timestamps
    end
  end
end
