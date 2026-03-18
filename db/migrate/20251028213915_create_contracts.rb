class CreateContracts < ActiveRecord::Migration[8.1]
  def change
    create_table :contracts do |t|
      t.date :start_date
      t.date :end_date
      t.string :contract_type
      t.string :object_name
      t.decimal :total_value, precision: 14, scale: 2
      t.string :process
      t.string :notice_number
      t.date :limit_date
      t.decimal :monthly_value, precision: 14, scale: 2

      t.timestamps
    end
  end
end
