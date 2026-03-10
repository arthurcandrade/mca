class CreateRoles < ActiveRecord::Migration[8.1]
  def change
    create_table :roles do |t|
      t.string :name, null: false
      t.string :slug, null: false

      t.timestamps
    end
    add_index :roles, :slug, unique: true
  end
end
