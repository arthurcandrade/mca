class CreateContractPlans < ActiveRecord::Migration[8.1]
  def change
    create_table :contract_plans do |t|
      t.string :pca_code
      t.string :pca_year
      t.string :object_name
      t.string :process
      t.references :department, foreign_key: true
      t.string :description
      t.string :justification
      t.decimal :estimated_value, precision: 14, scale: 2
      t.integer :priority_level, default: 0
      t.date :estimated_date
      t.string :pendency_description
      t.string :local_description
      t.references :contract_type, foreign_key: true
      t.date :registration_date
      t.integer :status, default: 0
      t.integer :contract_model, default: 0
      t.integer :step, default: 0
      t.references :financial_resource_type, null: false

      t.timestamps
    end
  end
end
