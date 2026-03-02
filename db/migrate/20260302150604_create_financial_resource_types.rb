class CreateFinancialResourceTypes < ActiveRecord::Migration[8.1]
  def change
    create_table :financial_resource_types do |t|
      t.string :name
      t.boolean :active, default: true

      t.timestamps
    end
  end
end
