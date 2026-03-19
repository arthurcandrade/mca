class CreateContracts < ActiveRecord::Migration[8.1]
  def change
    create_table :contracts do |t|
      t.date :start_date
      t.date :end_date
      t.string :contract_type
      t.string :object_name
      t.monetize :total_value
      t.string :process
      t.string :notice_number
      t.date :limit_date
      t.monetize :monthly_value

      t.timestamps
    end
  end
end
