class CreateContractPlans < ActiveRecord::Migration[8.1]
  def change
    create_table :contract_plans do |t|
      t.string :pca_code
      t.string :pca_year
      t.string :object_name
      t.string :process
      t.references :contracting_area, foreign_key: true
      t.string :description
      t.string :justification
      t.decimal :estimated_value
      t.integer :priority_level, default: 0
      t.date :estimated_date
      t.string :pendency_description
      t.string :local_description
      t.references :contract_type, foreign_key: true
      t.date :registration_date
      t.references :contract_status, foreign_key: true
      t.references :contract_model, null: false, foreign_key: true
      t.references :plan_step, foreign_key: true
      t.references :financial_resource_type, null: false

      t.timestamps
    end
  end
end
