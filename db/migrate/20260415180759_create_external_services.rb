class CreateExternalServices < ActiveRecord::Migration[8.1]
  def change
    create_table :external_services do |t|
      t.string :name, null: false
      t.string :slug
      t.string :url, null: false
      t.integer :category, null: false, default: 0
      t.boolean :active, null: false, default: true

      t.timestamps
    end

    add_index :external_services, :name, unique: true, name: "index_external_services_on_name"
    add_index :external_services, :slug, unique: true, name: "index_external_services_on_slug"
    add_index :external_services, [:active, :category], name: "index_external_services_on_active_and_category"

    reversible do |dir|
      dir.up { add_audit_trigger(:external_services) }
    end
  end
end
